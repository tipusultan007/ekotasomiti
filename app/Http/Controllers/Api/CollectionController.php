<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\SavingsDepositRequest;
use App\Http\Requests\Api\LoanRepayRequest;
use App\Models\AuditLog;
use App\Models\Area;
use App\Models\Loan;
use App\Models\SavingsAccount;
use App\Models\SavingsTransaction;
use App\Models\LoanTransaction;
use App\Services\CollectionSheetService;
use App\Services\LoanRepaymentService;
use App\Services\SavingsTransactionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Contracts\Cache\LockTimeoutException;
use Illuminate\Support\Facades\Cache;

class CollectionController extends Controller
{
    protected const FREQUENCIES = CollectionSheetService::FREQUENCIES;

    public function __construct(protected CollectionSheetService $sheetService)
    {
    }

    public function savingsSheet(Request $request, string $frequency): JsonResponse
    {
        abort_unless(in_array($frequency, self::FREQUENCIES, true), 404);

        $date = $request->input('date', now()->toDateString());
        $officer = $request->user();
        $areaId = $request->filled('area_id') ? (int) $request->input('area_id') : null;

        $accounts = $this->sheetService
            ->savingsQuery($officer, $frequency, $date, $areaId, null, true, true)
            ->get();

        $rows = $accounts->map(fn ($account) => $this->sheetService->toApiSavingsRow($account, $date));

        $transactions = $this->sheetService->savingsTransactions($officer, $frequency, $date, $areaId);

        $totals = [
            'expected' => $rows->sum('expected'),
            'collected' => $rows->sum('collected'),
            'fund' => (float) $transactions->sum('fund_amount'),
            'month_fund' => $rows->sum('fund'),
            'today_fund' => (float) $transactions->sum('fund_amount'),
            'net_savings' => $rows->sum('net_savings'),
            'due' => $rows->sum('due'),
            'overdue' => 0,
            'collected_count' => $rows->where('status', '!=', 'due')->count(),
        ];

        return response()->json([
            'rows' => $rows,
            'totals' => $totals,
            'date' => $date,
            'frequency' => $frequency,
            'transactions' => $transactions,
        ]);
    }

    public function loanSheet(Request $request, string $frequency): JsonResponse
    {
        abort_unless(in_array($frequency, self::FREQUENCIES, true), 404);

        $date = $request->input('date', now()->toDateString());
        $officer = $request->user();
        $areaId = $request->filled('area_id') ? (int) $request->input('area_id') : null;

        $loans = $this->sheetService
            ->loanQuery($officer, $frequency, $date, $areaId, null, true, true)
            ->get();

        $rows = $loans->map(fn ($loan) => $this->sheetService->toApiLoanRow($loan, $date, $frequency));

        $transactions = $this->sheetService->loanTransactions($officer, $frequency, $date, $areaId);

        $totals = [
            'due_today' => $rows->sum('due_today'),
            'overdue' => $rows->sum('overdue'),
            'collected' => $rows->sum('collected'),
            'fund' => (float) $transactions->sum('fund_amount'),
            'month_fund' => $rows->sum('fund'),
            'today_fund' => (float) $transactions->sum('fund_amount'),
            'gross_collected' => $rows->sum('gross_collected'),
            'total_due' => $rows->sum('total_due'),
        ];

        return response()->json([
            'rows' => $rows,
            'totals' => $totals,
            'date' => $date,
            'frequency' => $frequency,
            'transactions' => $transactions,
        ]);
    }

    public function savingsDeposit(SavingsDepositRequest $request): JsonResponse
    {
        $data = $request->validated();

        $account = SavingsAccount::findOrFail($data['account_id']);
        $officer = $request->user();

        if (! $officer->hasAnyRole(['super_admin', 'admin', 'manager', 'cashier'])) {
            abort_unless(in_array($account->area_id, $officer->officerAreaIds()), 403);
        }

        $reference = $this->offlineReference($data['local_id'] ?? null);

        return $this->withCollectionLock($officer->id, $reference, function () use ($account, $data, $officer, $reference) {
            $txn = $reference ? $this->findPostedByReference('savings', $officer->id, $reference) : null;
            $duplicate = (bool) $txn;

            if (! $txn) {
                $payload = [
                    'amount' => $data['amount'],
                    'txn_date' => $data['txn_date'],
                    'collection_date' => $data['txn_date'],
                    'payment_method' => $data['payment_method'] ?? 'cash',
                    'notes' => $data['notes'] ?? null,
                    'field_officer_id' => $officer->id,
                    'reference' => $reference,
                ];

                try {
                    $txn = app(SavingsTransactionService::class)->deposit($account, $payload);
                } catch (\RuntimeException $e) {
                    return response()->json(['message' => __($e->getMessage())], 422);
                }

                AuditLog::record('savings_collection.created', $txn, [], $txn->toArray());
            }

            return response()->json([
                'message' => "Installment collected for A/C {$account->account_no}. Receipt: {$txn->txn_no}",
                'duplicate' => $duplicate,
                'transaction' => [
                    'id' => $txn->id,
                    'txn_no' => $txn->txn_no,
                    'amount' => $txn->amount,
                    'balance_after' => $txn->balance_after,
                ],
            ]);
        });
    }

    public function loanRepay(LoanRepayRequest $request): JsonResponse
    {
        $data = $request->validated();

        $loan = Loan::findOrFail($data['loan_id']);
        $officer = $request->user();

        if (! $officer->hasAnyRole(['super_admin', 'admin', 'manager', 'cashier'])) {
            abort_unless(in_array($loan->area_id, $officer->officerAreaIds()), 403);
        }

        $reference = $this->offlineReference($data['local_id'] ?? null);

        return $this->withCollectionLock($officer->id, $reference, function () use ($loan, $data, $officer, $reference) {
            $txn = $reference ? $this->findPostedByReference('loan', $officer->id, $reference) : null;
            $duplicate = (bool) $txn;

            if (! $txn) {
                $payload = [
                    'amount' => $data['amount'],
                    'collection_date' => $data['collection_date'],
                    'payment_method' => $data['payment_method'] ?? 'cash',
                    'notes' => $data['notes'] ?? null,
                    'field_officer_id' => $officer->id,
                    'reference' => $reference,
                ];

                try {
                    $txn = app(LoanRepaymentService::class)->collect($loan, $payload);
                } catch (\RuntimeException $e) {
                    return response()->json(['message' => __($e->getMessage())], 422);
                }

                AuditLog::record('loan_collection.created', $txn, [], $txn->toArray());
            }

            return response()->json([
                'message' => "Installment collected for A/C {$loan->account_no}. Receipt: {$txn->txn_no}",
                'duplicate' => $duplicate,
                'transaction' => [
                    'id' => $txn->id,
                    'txn_no' => $txn->txn_no,
                    'amount' => $txn->amount,
                    'principal_paid' => $txn->principal_paid,
                    'interest_paid' => $txn->interest_paid,
                ],
            ]);
        });
    }

    /**
     * Client-generated ids (mobile `local_id`) are stored as the transaction
     * reference so that a retried request never posts the same collection twice.
     */
    protected function offlineReference(?string $localId): ?string
    {
        return ($localId !== null && $localId !== '') ? mb_substr('offline:'.$localId, 0, 191) : null;
    }

    protected function findPostedByReference(string $type, int $officerId, string $reference): SavingsTransaction|LoanTransaction|null
    {
        return ($type === 'savings' ? SavingsTransaction::query() : LoanTransaction::query())
            ->where('field_officer_id', $officerId)
            ->where('reference', $reference)
            ->where('status', 'posted')
            ->first();
    }

    /** Serialises requests for the same local_id (direct POST and batch sync share the lock). */
    protected function withCollectionLock(int $officerId, ?string $reference, \Closure $callback): JsonResponse
    {
        if (! $reference) {
            return $callback();
        }

        $lock = Cache::lock("collection_sync:{$officerId}:{$reference}", 30);

        try {
            $lock->block(10);
        } catch (LockTimeoutException) {
            return response()->json([
                'message' => __('This collection is already being processed. Please wait a moment.'),
            ], 409);
        }

        try {
            return $callback();
        } finally {
            $lock->release();
        }
    }

    public function syncBatch(Request $request): JsonResponse
    {
        $officer = $request->user();
        $isStaff = $officer->hasAnyRole(['super_admin', 'admin', 'manager', 'cashier']);
        $officerAreaIds = $officer->officerAreaIds();

        $request->validate([
            'collections' => 'required|array|min:1',
            'collections.*.type' => 'required|in:savings,loan',
            'collections.*.amount' => 'required|numeric|min:1',
            'collections.*.account_id' => 'required_if:collections.*.type,savings|nullable|integer',
            'collections.*.loan_id' => 'required_if:collections.*.type,loan|nullable|integer',
            'collections.*.txn_date' => 'nullable|date',
            'collections.*.collection_date' => 'nullable|date',
            'collections.*.payment_method' => 'nullable|string',
            'collections.*.notes' => 'nullable|string',
            'collections.*.local_id' => 'nullable|string',
        ]);

        $collections = $request->input('collections', []);
        $results = [];
        $syncedCount = 0;
        $failedCount = 0;

        foreach ($collections as $index => $item) {
            $localId = $item['local_id'] ?? "item_{$index}";
            $type = $item['type'];
            $amount = (float) $item['amount'];
            $date = $item['txn_date'] ?? $item['collection_date'] ?? now()->toDateString();
            $paymentMethod = $item['payment_method'] ?? 'cash';
            $notes = $item['notes'] ?? null;

            // Idempotency: a client-generated local_id is stored as the transaction reference,
            // so a retried sync (e.g. after a timeout where the server already committed)
            // returns the original transaction instead of posting a duplicate.
            $reference = $this->offlineReference($item['local_id'] ?? null);
            $lock = $reference ? Cache::lock("collection_sync:{$officer->id}:{$reference}", 30) : null;

            try {
                try {
                    $lock?->block(10);
                } catch (LockTimeoutException) {
                    $lock = null; // not ours to release
                    throw new \RuntimeException('Another sync for this item is in progress. Please retry.');
                }

                if ($reference) {
                    $existing = $this->findPostedByReference($type, $officer->id, $reference);

                    if ($existing) {
                        $results[] = [
                            'local_id' => $localId,
                            'status' => 'success',
                            'duplicate' => true,
                            'type' => $type,
                            'id' => $existing->id,
                            'txn_no' => $existing->txn_no,
                            'amount' => (float) $existing->amount,
                        ];
                        $syncedCount++;

                        continue;
                    }
                }

                if ($type === 'savings') {
                    $account = SavingsAccount::find($item['account_id'] ?? null);
                    if (! $account) {
                        throw new \RuntimeException("Savings account #{$item['account_id']} not found.");
                    }
                    if (! $isStaff && ! in_array($account->area_id, $officerAreaIds, true)) {
                        throw new \RuntimeException("Savings A/C {$account->account_no} is outside your assigned area.");
                    }

                    $payload = [
                        'amount' => $amount,
                        'txn_date' => $date,
                        'collection_date' => $date,
                        'payment_method' => $paymentMethod,
                        'notes' => $notes,
                        'field_officer_id' => $officer->id,
                        'reference' => $reference,
                    ];

                    $txn = app(SavingsTransactionService::class)->deposit($account, $payload);
                    AuditLog::record('savings_collection.created', $txn, [], $txn->toArray());

                    $results[] = [
                        'local_id' => $localId,
                        'status' => 'success',
                        'type' => 'savings',
                        'id' => $txn->id,
                        'txn_no' => $txn->txn_no,
                        'account_no' => $account->account_no,
                        'amount' => (float) $txn->amount,
                        'balance_after' => (float) $txn->balance_after,
                    ];
                    $syncedCount++;
                } elseif ($type === 'loan') {
                    $loan = Loan::find($item['loan_id'] ?? null);
                    if (! $loan) {
                        throw new \RuntimeException("Loan #{$item['loan_id']} not found.");
                    }
                    if (! $isStaff && ! in_array($loan->area_id, $officerAreaIds, true)) {
                        throw new \RuntimeException("Loan A/C {$loan->account_no} is outside your assigned area.");
                    }

                    $payload = [
                        'amount' => $amount,
                        'collection_date' => $date,
                        'payment_method' => $paymentMethod,
                        'notes' => $notes,
                        'field_officer_id' => $officer->id,
                        'reference' => $reference,
                    ];

                    $txn = app(LoanRepaymentService::class)->collect($loan, $payload);
                    AuditLog::record('loan_collection.created', $txn, [], $txn->toArray());

                    $results[] = [
                        'local_id' => $localId,
                        'status' => 'success',
                        'type' => 'loan',
                        'id' => $txn->id,
                        'txn_no' => $txn->txn_no,
                        'loan_no' => $loan->loan_no,
            'account_no' => $loan->account_no,
                        'amount' => (float) $txn->amount,
                        'principal_paid' => (float) $txn->principal_paid,
                        'interest_paid' => (float) $txn->interest_paid,
                    ];
                    $syncedCount++;
                }
            } catch (\Exception $e) {
                $failedCount++;
                $results[] = [
                    'local_id' => $localId,
                    'status' => 'failed',
                    'type' => $type,
                    'error' => $e->getMessage(),
                ];
            } finally {
                $lock?->release();
            }
        }

        return response()->json([
            'message' => "Batch sync completed: {$syncedCount} succeeded, {$failedCount} failed.",
            'synced_count' => $syncedCount,
            'failed_count' => $failedCount,
            'results' => $results,
        ]);
    }
}
