<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\Response;

/**
 * Server-side protection against double submission of financial forms.
 *
 * Each form carries a one-time `_idempotency_key` (see the `@idempotencyKey`
 * Blade directive). The first request with a key claims it through a unique
 * index; any repeat of the same key (double-click, browser back + resubmit,
 * retry after a slow response) is rejected without touching the ledger.
 *
 * Keys are released again when the request fails (validation or business
 * error), so the user can correct the form and submit it again.
 */
class EnsureIdempotentSubmission
{
    public const FIELD = '_idempotency_key';

    /** Keys older than this are pruned. */
    public const RETENTION_HOURS = 48;

    public function handle(Request $request, Closure $next): Response
    {
        if (! in_array($request->method(), ['POST', 'PUT', 'PATCH', 'DELETE'], true)) {
            return $next($request);
        }

        $key = (string) $request->input(self::FIELD, $request->header('Idempotency-Key', ''));
        if ($key === '') {
            return $next($request);
        }

        if (! preg_match('/^[A-Za-z0-9\-_]{16,100}$/', $key)) {
            abort(422, __('Invalid form token. Please reload the page and try again.'));
        }

        $hash = hash('sha256', ($request->user()?->id ?? 'guest') . '|' . $key);

        try {
            DB::table('idempotency_keys')->insert([
                'key_hash' => $hash,
                'user_id' => $request->user()?->id,
                'route' => substr((string) $request->route()?->getName(), 0, 120),
                'status' => 'processing',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        } catch (UniqueConstraintViolationException) {
            return $this->duplicateResponse($request, $hash);
        }

        try {
            $response = $next($request);
        } catch (\Throwable $e) {
            $this->release($hash);
            throw $e;
        }

        if ($this->succeeded($request, $response)) {
            DB::table('idempotency_keys')->where('key_hash', $hash)->update([
                'status' => 'completed',
                'response_location' => $response instanceof RedirectResponse
                    ? substr($response->getTargetUrl(), 0, 500)
                    : null,
                'updated_at' => now(),
            ]);
        } else {
            $this->release($hash);
        }

        if (random_int(1, 50) === 1) {
            DB::table('idempotency_keys')->where('created_at', '<', now()->subHours(self::RETENTION_HOURS))->delete();
        }

        return $response;
    }

    protected function succeeded(Request $request, Response $response): bool
    {
        if ($response->getStatusCode() >= 400) {
            return false;
        }

        if ($request->hasSession()) {
            // Only look at data flashed by *this* request (not leftovers from the previous page).
            $flashed = (array) $request->session()->get('_flash.new', []);
            if (array_intersect(['errors', 'error', 'warning'], $flashed)) {
                return false;
            }
        }

        if ($response instanceof JsonResponse) {
            $data = $response->getData(true);
            if (is_array($data) && (($data['success'] ?? true) === false)) {
                return false;
            }
        }

        return true;
    }

    protected function release(string $hash): void
    {
        DB::table('idempotency_keys')->where('key_hash', $hash)->delete();
    }

    protected function duplicateResponse(Request $request, string $hash): Response
    {
        $record = DB::table('idempotency_keys')->where('key_hash', $hash)->first();
        $processing = $record?->status === 'processing';

        $message = $processing
            ? __('This submission is still being processed. Please wait a moment.')
            : __('This form was already submitted. The duplicate was ignored, nothing was recorded twice.');

        if ($request->expectsJson()) {
            return response()->json([
                'success' => false,
                'duplicate' => true,
                'message' => $message,
            ], 409);
        }

        $target = (! $processing && $record?->response_location)
            ? redirect()->to($record->response_location)
            : redirect()->back();

        return $target->with('warning', $message);
    }
}
