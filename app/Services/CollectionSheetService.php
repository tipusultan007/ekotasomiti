<?php

namespace App\Services;

use App\Models\Loan;
use App\Models\LoanTransaction;
use App\Models\SavingsAccount;
use App\Models\SavingsTransaction;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Carbon;

/**
 * Shared collection-sheet query and row-building logic used by both the web
 * CollectionController and the mobile Api\CollectionController.
 */
class CollectionSheetService
{
    public const FREQUENCIES = ['daily', 'weekly', 'monthly'];

    public function savingsQuery(
        User $user,
        string $frequency,
        string $date,
        ?int $areaId = null,
        ?int $accountId = null,
        bool $scopeAllNonAdmins = false,
        bool $slimRelations = false
    ): Builder {
        $parsedDate = Carbon::parse($date);
        $month = $parsedDate->month;
        $year = $parsedDate->year;

        $relations = [
            $slimRelations ? 'member:id,member_no,name,mobile' : 'member',
            $slimRelations ? 'program:id,name,code,frequency' : 'program',
            'transactions' => fn ($q) => $q->where('status', 'posted')
                ->where(function ($sq) use ($frequency, $date, $month, $year) {
                    if ($frequency === 'monthly') {
                        $sq->where(fn ($ssq) => $ssq->whereYear('txn_date', $year)->whereMonth('txn_date', $month))
                            ->orWhereDate('txn_date', '<=', $date);
                    } else {
                        $sq->whereDate('txn_date', '<=', $date);
                    }
                }),
        ];

        $query = SavingsAccount::with($relations)
            ->where('status', 'active')
            ->whereHas('program', fn ($q) => $q->where('frequency', $frequency));

        if ($scopeAllNonAdmins ? ! $user->hasAnyRole(['super_admin', 'admin']) : $user->isFieldOfficer()) {
            $query->whereIn('area_id', $user->officerAreaIds());
        }

        return $query
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($accountId, fn ($q) => $q->whereKey($accountId))
            ->orderBy('account_no');
    }

    public function loanQuery(
        User $user,
        string $frequency,
        string $date,
        ?int $areaId = null,
        ?int $loanId = null,
        bool $scopeAllNonAdmins = false,
        bool $slimRelations = false
    ): Builder {
        $parsedDate = Carbon::parse($date);
        $month = $parsedDate->month;
        $year = $parsedDate->year;

        $relations = [
            $slimRelations ? 'member:id,member_no,name,mobile' : 'member',
            $slimRelations ? 'product:id,name,code,frequency' : 'product',
            'schedules',
            'transactions' => fn ($q) => $q->where('type', 'repayment')
                ->where('status', 'posted')
                ->where(function ($sq) use ($frequency, $date, $month, $year) {
                    if ($frequency === 'monthly') {
                        $sq->where(fn ($ssq) => $ssq->whereYear('txn_date', $year)->whereMonth('txn_date', $month))
                            ->orWhereDate('txn_date', '<=', $date);
                    } else {
                        $sq->whereDate('txn_date', '<=', $date);
                    }
                }),
        ];

        $query = Loan::with($relations)
            ->where(function ($q) use ($date, $frequency, $month, $year) {
                $q->whereIn('status', ['disbursed', 'active', 'overdue'])
                    ->orWhereHas('transactions', function ($tq) use ($date, $frequency, $month, $year) {
                        $tq->where('status', 'posted')
                            ->where('type', 'repayment')
                            ->when(
                                $frequency === 'monthly',
                                fn ($stq) => $stq->whereYear('txn_date', $year)->whereMonth('txn_date', $month),
                                fn ($stq) => $stq->whereDate('txn_date', $date)
                            );
                    });
            })
            ->where('frequency', $frequency)
            ->where(function ($q) use ($date, $frequency, $month, $year) {
                $q->whereHas('schedules', function ($sq) use ($date, $frequency, $month, $year) {
                    if ($frequency === 'monthly') {
                        $sq->where(fn ($ssq) => $ssq->whereYear('due_date', $year)->whereMonth('due_date', $month))
                            ->orWhere(fn ($ssq) => $ssq->where('due_date', '<=', $date)->whereIn('status', ['due', 'partial', 'overdue']));
                    } else {
                        $sq->whereDate('due_date', $date)
                            ->orWhere(fn ($ssq) => $ssq->where('due_date', '<', $date)->whereIn('status', ['due', 'partial', 'overdue']));
                    }
                })
                ->orWhereHas('transactions', function ($tq) use ($date, $frequency, $month, $year) {
                    $tq->where('status', 'posted')
                        ->where('type', 'repayment')
                        ->when(
                            $frequency === 'monthly',
                            fn ($stq) => $stq->whereYear('txn_date', $year)->whereMonth('txn_date', $month),
                            fn ($stq) => $stq->whereDate('txn_date', $date)
                        );
                });
            });

        if ($scopeAllNonAdmins ? ! $user->hasAnyRole(['super_admin', 'admin']) : $user->isFieldOfficer()) {
            $query->whereIn('area_id', $user->officerAreaIds());
        }

        return $query
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($loanId, fn ($q) => $q->whereKey($loanId))
            ->orderBy('loan_no');
    }

    public function savingsTransactions(
        User $user,
        string $frequency,
        string $date,
        ?int $areaId = null,
        ?int $accountId = null
    ): Collection {
        return SavingsTransaction::with(['account.member', 'account.program', 'fieldOfficer', 'receiver'])
            ->where('status', 'posted')
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereDate('txn_date', $date)
            ->whereHas('account', fn ($q) => $q->whereHas('program', fn ($p) => $p->where('frequency', $frequency)))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', $user->id)->orWhere('received_by', $user->id)))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($accountId, fn ($q) => $q->where('savings_account_id', $accountId))
            ->orderByDesc('txn_date')
            ->get();
    }

    public function loanTransactions(
        User $user,
        string $frequency,
        string $date,
        ?int $areaId = null,
        ?int $loanId = null
    ): Collection {
        return LoanTransaction::with(['loan.member', 'loan.product', 'fieldOfficer', 'receiver'])
            ->where('status', 'posted')
            ->where('type', 'repayment')
            ->whereDate('txn_date', $date)
            ->whereHas('loan', fn ($q) => $q->where('frequency', $frequency))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', $user->id)->orWhere('received_by', $user->id)))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($loanId, fn ($q) => $q->where('loan_id', $loanId))
            ->orderByDesc('txn_date')
            ->get();
    }

    public function buildSavingsRow(SavingsAccount $account, string $date): object
    {
        $expected = (float) $account->expected_deposit;
        $isMonthly = ($account->program?->frequency === 'monthly');

        $txns = $account->transactions;
        $parsedDate = Carbon::parse($date);

        $collectedFilter = $isMonthly
            ? fn ($t) => in_array($t->type, ['deposit', 'account_opening']) &&
                $t->txn_date->year === $parsedDate->year &&
                $t->txn_date->month === $parsedDate->month
            : fn ($t) => in_array($t->type, ['deposit', 'account_opening']) &&
                $t->txn_date->toDateString() === $date;

        $periodTxns = $txns->filter($collectedFilter);
        $collected = (float) $periodTxns
            ->sum(fn ($t) => (float) ($t->gross_amount ?? (($t->amount ?? 0) + ($t->fund_amount ?? 0))));
        $fund = (float) $periodTxns->sum('fund_amount');
        $netSavings = (float) $periodTxns->sum('amount');

        $lastBefore = $txns->filter(fn ($t) => $t->txn_date->toDateString() < $date)->sortByDesc('txn_date')->first();
        $previousBalance = $lastBefore ? (float) $lastBefore->balance_after : (float) $account->opening_balance;

        return (object) [
            'account' => $account,
            'expected' => $expected,
            'collected' => $collected,
            'fund' => $fund,
            'net_savings' => $netSavings,
            'due' => max(0, $expected - $collected),
            'overdue' => 0,
            'previous_balance' => $previousBalance,
            'current_balance' => (float) $account->current_balance,
            'status' => $collected >= $expected ? 'paid' : ($collected > 0 ? 'partial' : 'due'),
        ];
    }

    public function toApiSavingsRow(SavingsAccount $account, string $date): object
    {
        $row = $this->buildSavingsRow($account, $date);

        return (object) [
            'account_id' => $account->id,
            'account_no' => $account->account_no,
            'member_name' => $account->member->name ?? '',
            'member_no' => $account->member->member_no ?? '',
            'mobile' => $account->member->mobile ?? '',
            'phone' => $account->member->mobile ?? '',
            'program_name' => $account->program->name ?? '',
            'frequency' => $account->program->frequency ?? '',
            'expected' => $row->expected,
            'collected' => $row->collected,
            'fund' => $row->fund,
            'net_savings' => $row->net_savings,
            'due' => $row->due,
            'overdue' => $row->overdue,
            'previous_balance' => $row->previous_balance,
            'current_balance' => $row->current_balance,
            'status' => $row->status,
        ];
    }

    public function buildLoanRow(Loan $loan, string $date, string $frequency = 'daily'): object
    {
        $parsedDate = Carbon::parse($date);
        $isMonthly = ($frequency === 'monthly');

        if ($isMonthly) {
            $currentSchedules = $loan->schedules->filter(
                fn ($s) => $s->due_date->year === $parsedDate->year && $s->due_date->month === $parsedDate->month
            );
            $pastSchedules = $loan->schedules->filter(
                fn ($s) => $s->due_date->year < $parsedDate->year || ($s->due_date->year === $parsedDate->year && $s->due_date->month < $parsedDate->month)
            );
        } else {
            $currentSchedules = $loan->schedules->filter(
                fn ($s) => $s->due_date->toDateString() === $date
            );
            $pastSchedules = $loan->schedules->filter(
                fn ($s) => $s->due_date->toDateString() < $date
            );
        }

        $collectedFilter = $isMonthly
            ? fn ($t) => in_array($t->type, ['repayment']) &&
                $t->status === 'posted' &&
                $t->txn_date->year === $parsedDate->year &&
                $t->txn_date->month === $parsedDate->month
            : fn ($t) => in_array($t->type, ['repayment']) &&
                $t->status === 'posted' &&
                $t->txn_date->toDateString() === $date;

        $periodTxns = $loan->transactions->filter($collectedFilter);
        $collected = (float) $periodTxns->sum('amount');
        $fund = (float) $periodTxns->sum('fund_amount');
        $grossCollected = (float) $periodTxns->sum(fn ($t) => (float) ($t->gross_amount ?? (($t->amount ?? 0) + ($t->fund_amount ?? 0))));

        $dueToday = (float) $currentSchedules->sum('total');
        $unpaidCurrent = (float) $currentSchedules->sum(fn ($s) => max(0, (float) $s->total - (float) $s->paid));
        $overdue = (float) $pastSchedules->sum(fn ($s) => max(0, (float) $s->total - (float) $s->paid));

        $totalDue = $overdue + $unpaidCurrent;
        $status = ($totalDue <= 0 && ($dueToday + $overdue > 0 || $collected > 0))
            ? 'paid'
            : ($collected > 0 ? 'partial' : ($overdue > 0 ? 'overdue' : 'due'));

        return (object) [
            'loan' => $loan,
            'due_today' => $dueToday,
            'overdue' => $overdue,
            'collected' => $collected,
            'fund' => $fund,
            'gross_collected' => $grossCollected,
            'total_due' => $totalDue,
            'outstanding' => (float) $loan->outstanding,
            'status' => $status,
        ];
    }

    public function toApiLoanRow(Loan $loan, string $date, string $frequency = 'daily'): object
    {
        $row = $this->buildLoanRow($loan, $date, $frequency);

        return (object) [
            'loan_id' => $loan->id,
            'loan_no' => $loan->loan_no,
            'member_name' => $loan->member->name ?? '',
            'member_no' => $loan->member->member_no ?? '',
            'mobile' => $loan->member->mobile ?? '',
            'phone' => $loan->member->mobile ?? '',
            'product_name' => $loan->product->name ?? '',
            'installment_amount' => (float) $loan->installment_amount,
            'due_today' => $row->due_today,
            'overdue' => $row->overdue,
            'collected' => $row->collected,
            'fund' => $row->fund,
            'gross_collected' => $row->gross_collected,
            'total_due' => $row->total_due,
            'outstanding' => $row->outstanding,
            'status' => $row->status,
        ];
    }

    public function periodsElapsedBefore(SavingsAccount $account, string $date): int
    {
        $opening = $account->opening_date ? Carbon::parse($account->opening_date) : $account->created_at;
        $target = Carbon::parse($date)->subDay();

        if ($target->lt($opening)) {
            return 0;
        }

        return match ($account->program->frequency ?? 'daily') {
            'weekly' => $opening->diffInWeeks($target),
            'monthly' => $opening->diffInMonths($target),
            default => $opening->diffInDays($target),
        };
    }
}
