<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureFieldOfficer
{
    public function handle(Request $request, Closure $next): Response
    {
        if (! $request->user() || ! $request->user()->canAccessMobileApp()) {
            return response()->json(['message' => 'Unauthorized. Staff or field officer access required.'], 403);
        }

        return $next($request);
    }
}
