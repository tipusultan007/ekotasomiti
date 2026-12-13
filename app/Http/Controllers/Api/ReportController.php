<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Area;
use App\Models\CashTransaction;
use App\Models\Expense;
use App\Models\Income;
use App\Models\Loan;
use App\Models\LoanSchedule;
use App\Models\LoanTransaction;
use App\Models\Member;
use App\Models\SavingsAccount;
use App\Models\SavingsTransaction;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class ReportController extends Controller
{
    public function collections(Request $request): JsonResponse
    {
        $officer = $request->user();
        $isFieldOfficer = $officer->isFieldOfficer() && ! $officer->hasAnyRole(['super_admin', 'admin', 'manager', 'cashier', 'accountant']);
        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());
        $type = $request->input('type', 'both');

        $savingsQuery = SavingsTransaction::with(['account.member', 'account.program', 'member', 'program'])
            ->where('status', 'posted')
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereDate('txn_date', '>=', $dateFrom)
            ->whereDate('txn_date', '<=', $dateTo);

        $loanQuery = LoanTransaction::with(['loan.member', 'loan.product', 'member'])
            ->where('status', 'posted')
            ->where('type', 'repayment')
            ->whereDate('txn_date', '>=', $dateFrom)
            ->whereDate('txn_date', '<=', $dateTo);

        if ($isFieldOfficer) {
            $savingsQuery->where(fn ($q) => $q->where('field_officer_id', $officer->id)->orWhere('received_by', $officer->id));
            $loanQuery->where(fn ($q) => $q->where('field_officer_id', $officer->id)->orWhere('received_by', $officer->id));
        } elseif ($request->filled('officer_id')) {
            $targetOfficerId = (int) $request->input('officer_id');
            $savingsQuery->where(fn ($q) => $q->where('field_officer_id', $targetOfficerId)->orWhere('received_by', $targetOfficerId));
            $loanQuery->where(fn ($q) => $q->where('field_officer_id', $targetOfficerId)->orWhere('received_by', $targetOfficerId));
        }

        $savingsTotal = 0;
        $loanTotal = 0;
        $loanPrincipal = 0;
        $loanInterest = 0;

        $savingsTransactions = collect();
        $loanTransactions = collect();

        if (in_array($type, ['savings', 'both'])) {
            $savingsTransactions = $savingsQuery->orderByDesc('txn_date')->orderByDesc('id')->get();
            $savingsTotal = (float) $savingsTransactions->sum('amount');
        }

        if (in_array($type, ['loan', 'both'])) {
            $loanTransactions = $loanQuery->orderByDesc('txn_date')->orderByDesc('id')->get();
            $loanTotal = (float) $loanTransactions->sum('amount');
            $loanPrincipal = (float) $loanTransactions->sum('principal_paid');
            $loanInterest = (float) $loanTransactions->sum('interest_paid');
        }

        return response()->json([
            'date_from' => $dateFrom,
            'date_to' => $dateTo,
            'summary' => [
                'savings_total' => $savingsTotal,
                'loan_total' => $loanTotal,
                'loan_principal' => $loanPrincipal,
                'loan_interest' => $loanInterest,
                'grand_total' => $savingsTotal + $loanTotal,
            ],
            'savings_transactions' => $savingsTransactions->map(fn ($t) => [
                'id' => $t->id,
                'txn_no' => $t->txn_no,
                'member_name' => $t->member?->name ?? $t->account?->member?->name ?? '',
                'member_no' => $t->member?->member_no ?? $t->account?->member?->member_no ?? '',
                'account_no' => $t->account->account_no ?? '',
                'program' => $t->program?->name ?? $t->account?->program?->name ?? '',
                'amount' => (float) $t->amount,
                'date' => $t->txn_date ? (is_string($t->txn_date) ? $t->txn_date : $t->txn_date->toDateString()) : '',
                'payment_method' => $t->payment_method,
            ]),
            'loan_transactions' => $loanTransactions->map(fn ($t) => [
                'id' => $t->id,
                'txn_no' => $t->txn_no,
                'member_name' => $t->member?->name ?? $t->loan?->member?->name ?? '',
                'member_no' => $t->member?->member_no ?? $t->loan?->member?->member_no ?? '',
                'loan_no' => $t->loan->loan_no ?? '',
                'product' => $t->loan?->product?->name ?? '',
                'amount' => (float) $t->amount,
                'principal_paid' => (float) $t->principal_paid,
                'interest_paid' => (float) $t->interest_paid,
                'date' => $t->txn_date ? (is_string($t->txn_date) ? $t->txn_date : $t->txn_date->toDateString()) : '',
                'payment_method' => $t->payment_method,
            ]),
        ]);
    }

    public function summary(Request $request): JsonResponse
    {
        $user = $request->user();
        $areaScope = $user->isFieldOfficer() ? $user->officerAreaIds() : null;
        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());
        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;

        $savingsBase = fn () => SavingsTransaction::query()
            ->where('status', 'posted')
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', $user->id)->orWhere('received_by', $user->id)));

        $loanBase = fn () => Loan::query()
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where('field_officer_id', $user->id));

        $collection = (float) $savingsBase()
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->sum('amount');

        $withdrawn = (float) $savingsBase()
            ->where('type', 'withdrawal')
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->sum('amount');

        $balanceAsOfEnd = (float) $savingsBase()
            ->whereDate('txn_date', '<=', $dateTo)
            ->whereIn('type', ['deposit', 'account_opening', 'withdrawal'])
            ->selectRaw("COALESCE(SUM(CASE WHEN type IN ('deposit','account_opening') THEN amount ELSE -amount END),0) as bal")
            ->value('bal');

        $loanProvided = (float) $loanBase()
            ->whereNotIn('status', ['cancelled', 'rejected'])
            ->whereBetween('disbursement_date', [$dateFrom, $dateTo])
            ->sum('principal_amount');

        $loanPaid = (float) LoanTransaction::query()
            ->where('status', 'posted')
            ->where('type', 'repayment')
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', $user->id)->orWhere('received_by', $user->id)))
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->sum('amount');

        $loanRemain = (float) $loanBase()
            ->whereIn('status', ['disbursed', 'active', 'overdue'])
            ->whereDate('disbursement_date', '<=', $dateTo)
            ->selectRaw("COALESCE(SUM(GREATEST(0, principal_amount - (SELECT COALESCE(SUM(principal_paid),0) FROM loan_transactions lt WHERE lt.loan_id = loans.id AND lt.status = 'posted' AND lt.type = 'repayment'))),0) as rem")
            ->value('rem');

        $savingsByProgram = $savingsBase()
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->whereIn('type', ['deposit', 'account_opening', 'withdrawal'])
            ->select('savings_program_id')
            ->selectRaw("COALESCE(SUM(CASE WHEN type IN ('deposit','account_opening') THEN amount ELSE 0 END),0) as collected")
            ->selectRaw("COALESCE(SUM(CASE WHEN type = 'withdrawal' THEN amount ELSE 0 END),0) as withdrawn")
            ->groupBy('savings_program_id')
            ->with('program:id,name')
            ->orderByDesc(DB::raw('collected'))
            ->get()
            ->map(fn ($r) => [
                'name' => $r->program?->name ?? '—',
                'collected' => (float) $r->collected,
                'withdrawn' => (float) $r->withdrawn,
            ]);

        $loanByProduct = $loanBase()
            ->whereNotIn('status', ['cancelled', 'rejected'])
            ->whereBetween('disbursement_date', [$dateFrom, $dateTo])
            ->select('loan_product_id', DB::raw('COALESCE(SUM(principal_amount),0) as provided'))
            ->groupBy('loan_product_id')
            ->with('product:id,name')
            ->orderByDesc(DB::raw('provided'))
            ->get();

        $repaidByProduct = LoanTransaction::query()
            ->where('loan_transactions.status', 'posted')
            ->where('loan_transactions.type', 'repayment')
            ->when($areaId, fn ($q) => $q->where('loan_transactions.area_id', $areaId))
            ->when($areaScope, fn ($q) => $q->whereIn('loan_transactions.area_id', $areaScope))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('loan_transactions.field_officer_id', $user->id)->orWhere('received_by', $user->id)))
            ->whereBetween('loan_transactions.txn_date', [$dateFrom, $dateTo])
            ->join('loans', 'loans.id', '=', 'loan_transactions.loan_id')
            ->select('loans.loan_product_id', DB::raw('COALESCE(SUM(loan_transactions.amount),0) as repaid'))
            ->groupBy('loans.loan_product_id')
            ->pluck('repaid', 'loan_product_id');

        return response()->json([
            'date_from' => $dateFrom,
            'date_to' => $dateTo,
            'summary' => [
                'savings_collection' => $collection,
                'savings_withdrawn' => $withdrawn,
                'net_savings' => $collection - $withdrawn,
                'savings_balance' => $balanceAsOfEnd,
                'loan_provided' => $loanProvided,
                'loan_paid' => $loanPaid,
                'loan_remain' => $loanRemain,
            ],
            'savings_by_program' => $savingsByProgram,
            'loan_by_product' => $loanByProduct->map(fn ($r) => [
                'name' => $r->product?->name ?? '—',
                'provided' => (float) $r->provided,
                'repaid' => (float) ($repaidByProduct[$r->loan_product_id] ?? 0),
            ]),
        ]);
    }

    public function savings(Request $request): JsonResponse
    {
        $user = $request->user();
        $areaScope = $user->isFieldOfficer() ? $user->officerAreaIds() : null;
        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());
        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;

        $txnQuery = SavingsTransaction::query()
            ->where('status', 'posted')
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', $user->id)->orWhere('received_by', $user->id)))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->whereDate('txn_date', '>=', $dateFrom)
            ->whereDate('txn_date', '<=', $dateTo);

        $txnAgg = (clone $txnQuery)
            ->selectRaw("
                COALESCE(SUM(CASE WHEN type IN ('deposit', 'account_opening') THEN CASE WHEN COALESCE(gross_amount, 0) > 0 THEN gross_amount ELSE amount END ELSE 0 END), 0) as total_savings,
                SUM(CASE WHEN type IN ('deposit', 'account_opening') THEN 1 ELSE 0 END) as deposit_count,
                COALESCE(SUM(CASE WHEN type = 'withdrawal' THEN amount ELSE 0 END), 0) as total_withdraw,
                SUM(CASE WHEN type = 'withdrawal' THEN 1 ELSE 0 END) as withdraw_count
            ")
            ->first();

        $balancesQuery = SavingsAccount::active()
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId));

        $currentSavingsTotal = (float) (clone $balancesQuery)->sum('current_balance');
        $totalActiveAccounts = (int) (clone $balancesQuery)->count();

        $areaAccountAgg = (clone $balancesQuery)
            ->selectRaw('area_id, COUNT(*) as active_accounts, COALESCE(SUM(current_balance), 0) as balance')
            ->groupBy('area_id')
            ->get()
            ->keyBy('area_id');

        $areaTxnAgg = (clone $txnQuery)
            ->selectRaw("
                area_id,
                COALESCE(SUM(CASE WHEN type IN ('deposit', 'account_opening') THEN CASE WHEN COALESCE(gross_amount, 0) > 0 THEN gross_amount ELSE amount END ELSE 0 END), 0) as total_deposits,
                COALESCE(SUM(CASE WHEN type = 'withdrawal' THEN amount ELSE 0 END), 0) as total_withdrawals
            ")
            ->groupBy('area_id')
            ->get()
            ->keyBy('area_id');

        $areas = Area::query()
            ->when($areaScope, fn ($q) => $q->whereIn('id', $areaScope))
            ->when($areaId, fn ($q) => $q->where('id', $areaId))
            ->orderBy('name')
            ->get();

        $areaWise = [];
        foreach ($areas as $area) {
            $accRow = $areaAccountAgg->get($area->id);
            $txnRow = $areaTxnAgg->get($area->id);
            $activeAcc = (int) ($accRow->active_accounts ?? 0);
            $balance = (float) ($accRow->balance ?? 0);
            $deposits = (float) ($txnRow->total_deposits ?? 0);
            $withdrawals = (float) ($txnRow->total_withdrawals ?? 0);

            if ($activeAcc > 0 || $balance > 0 || $deposits > 0 || $withdrawals > 0) {
                $areaWise[] = [
                    'area_id' => $area->id,
                    'area_name' => $area->name,
                    'area_code' => $area->code,
                    'active_accounts' => $activeAcc,
                    'total_deposits' => $deposits,
                    'total_withdrawals' => $withdrawals,
                    'balance' => $balance,
                    'percentage' => $currentSavingsTotal > 0 ? round(($balance / $currentSavingsTotal) * 100, 1) : 0,
                ];
            }
        }

        $totalSavings = (float) ($txnAgg->total_savings ?? 0);
        $totalWithdraw = (float) ($txnAgg->total_withdraw ?? 0);

        return response()->json([
            'date_from' => $dateFrom,
            'date_to' => $dateTo,
            'summary' => [
                'total_savings' => $totalSavings,
                'deposit_count' => (int) ($txnAgg->deposit_count ?? 0),
                'total_withdraw' => $totalWithdraw,
                'withdraw_count' => (int) ($txnAgg->withdraw_count ?? 0),
                'net_savings' => $totalSavings - $totalWithdraw,
                'current_savings_total' => $currentSavingsTotal,
                'active_accounts' => $totalActiveAccounts,
            ],
            'area_wise' => $areaWise,
        ]);
    }

    public function loans(Request $request): JsonResponse
    {
        $user = $request->user();
        $areaScope = $user->isFieldOfficer() ? $user->officerAreaIds() : null;
        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());
        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;

        $disbursedQuery = Loan::query()
            ->whereNotIn('status', ['cancelled', 'rejected'])
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->whereDate('disbursement_date', '>=', $dateFrom)
            ->whereDate('disbursement_date', '<=', $dateTo);

        $disbAgg = (clone $disbursedQuery)
            ->selectRaw('COALESCE(SUM(principal_amount), 0) as total_provide, COUNT(*) as provided_count')
            ->first();

        $disbByArea = (clone $disbursedQuery)
            ->selectRaw('area_id, COALESCE(SUM(principal_amount), 0) as loan_provided')
            ->groupBy('area_id')
            ->pluck('loan_provided', 'area_id');

        $collQuery = LoanTransaction::query()
            ->where('status', 'posted')
            ->where('type', 'repayment')
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', $user->id)->orWhere('received_by', $user->id)))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->whereDate('txn_date', '>=', $dateFrom)
            ->whereDate('txn_date', '<=', $dateTo);

        $collAgg = (clone $collQuery)
            ->selectRaw('COALESCE(SUM(amount), 0) as total_coll, COALESCE(SUM(principal_paid), 0) as principal_coll, COALESCE(SUM(interest_paid), 0) as interest_earned, COALESCE(SUM(late_fee), 0) as late_fee_earned, COUNT(*) as coll_count')
            ->first();

        $collByArea = (clone $collQuery)
            ->selectRaw('area_id, COALESCE(SUM(amount), 0) as loan_collection, COALESCE(SUM(interest_paid), 0) as interest_earned')
            ->groupBy('area_id')
            ->get()
            ->keyBy('area_id');

        $activeByArea = Loan::query()
            ->whereIn('status', ['disbursed', 'active', 'overdue'])
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->selectRaw("
                area_id,
                COUNT(*) as active_loans,
                COALESCE(SUM(GREATEST(0, principal_amount - (
                    SELECT COALESCE(SUM(lt.principal_paid), 0)
                    FROM loan_transactions lt
                    WHERE lt.loan_id = loans.id AND lt.status = 'posted' AND lt.type = 'repayment'
                ))), 0) as loan_balance
            ")
            ->groupBy('area_id')
            ->get()
            ->keyBy('area_id');

        $overdueByArea = LoanSchedule::query()
            ->join('loans', 'loans.id', '=', 'loan_schedules.loan_id')
            ->whereIn('loans.status', ['disbursed', 'active', 'overdue'])
            ->whereIn('loan_schedules.status', ['due', 'partial'])
            ->whereDate('loan_schedules.due_date', '<', now()->toDateString())
            ->when($areaScope, fn ($q) => $q->whereIn('loans.area_id', $areaScope))
            ->when($areaId, fn ($q) => $q->where('loans.area_id', $areaId))
            ->selectRaw('loans.area_id, COALESCE(SUM(CASE WHEN loan_schedules.total > loan_schedules.paid THEN loan_schedules.total - loan_schedules.paid ELSE 0 END), 0) as overdue_amount')
            ->groupBy('loans.area_id')
            ->pluck('overdue_amount', 'area_id');

        $totalLoanBalance = (float) $activeByArea->sum('loan_balance');
        $totalOverdue = (float) $overdueByArea->sum();
        $activeLoansCount = (int) $activeByArea->sum('active_loans');

        $areas = Area::query()
            ->when($areaScope, fn ($q) => $q->whereIn('id', $areaScope))
            ->when($areaId, fn ($q) => $q->where('id', $areaId))
            ->orderBy('name')
            ->get();

        $areaWise = [];
        foreach ($areas as $area) {
            $activeRow = $activeByArea->get($area->id);
            $collRow = $collByArea->get($area->id);
            $activeCount = (int) ($activeRow->active_loans ?? 0);
            $balance = (float) ($activeRow->loan_balance ?? 0);
            $overdue = (float) ($overdueByArea[$area->id] ?? 0);
            $disbursed = (float) ($disbByArea[$area->id] ?? 0);
            $collected = (float) ($collRow->loan_collection ?? 0);
            $interest = (float) ($collRow->interest_earned ?? 0);

            if ($activeCount > 0 || $balance > 0 || $disbursed > 0 || $collected > 0) {
                $areaWise[] = [
                    'area_id' => $area->id,
                    'area_name' => $area->name,
                    'area_code' => $area->code,
                    'active_loans' => $activeCount,
                    'loan_provided' => $disbursed,
                    'loan_collection' => $collected,
                    'interest_earned' => $interest,
                    'loan_balance' => $balance,
                    'overdue' => $overdue,
                    'percentage' => $totalLoanBalance > 0 ? round(($balance / $totalLoanBalance) * 100, 1) : 0,
                ];
            }
        }

        return response()->json([
            'date_from' => $dateFrom,
            'date_to' => $dateTo,
            'summary' => [
                'total_loan_provide' => (float) ($disbAgg->total_provide ?? 0),
                'loans_provided_count' => (int) ($disbAgg->provided_count ?? 0),
                'loan_collection' => (float) ($collAgg->total_coll ?? 0),
                'principal_collected' => (float) ($collAgg->principal_coll ?? 0),
                'interest_earned' => (float) ($collAgg->interest_earned ?? 0),
                'late_fee_earned' => (float) ($collAgg->late_fee_earned ?? 0),
                'collection_count' => (int) ($collAgg->coll_count ?? 0),
                'loan_balance' => $totalLoanBalance,
                'active_loans_count' => $activeLoansCount,
                'overdue_amount' => $totalOverdue,
            ],
            'area_wise' => $areaWise,
        ]);
    }

    public function members(Request $request): JsonResponse
    {
        $user = $request->user();
        $areaScope = $user->isFieldOfficer() ? $user->officerAreaIds() : null;

        $query = Member::with(['area:id,name', 'fieldOfficer:id,name'])
            ->withSum('savingsAccounts as total_savings', 'current_balance')
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($request->filled('status'), fn ($q) => $q->where('status', $request->input('status')))
            ->when($request->filled('area_id'), fn ($q) => $q->where('area_id', $request->integer('area_id')))
            ->when($request->filled('search'), function ($q) use ($request) {
                $term = trim($request->input('search'));
                $q->where(fn ($sq) => $sq->where('name', 'like', "%{$term}%")
                    ->orWhere('member_no', 'like', "%{$term}%")
                    ->orWhere('mobile', 'like', "%{$term}%"));
            });

        $totalMembers = (clone $query)->count();
        $activeMembers = (clone $query)->where('status', 'active')->count();
        $paginator = $query->orderBy('member_no')->paginate(25);

        return response()->json([
            'summary' => [
                'total_members' => $totalMembers,
                'active_members' => $activeMembers,
            ],
            'members' => collect($paginator->items())->map(fn ($m) => [
                'id' => $m->id,
                'member_no' => $m->member_no,
                'name' => $m->name,
                'mobile' => $m->mobile ?? '',
                'status' => $m->status,
                'area_name' => $m->area?->name ?? '',
                'officer_name' => $m->fieldOfficer?->name ?? '',
                'membership_date' => $m->membership_date?->toDateString() ?? '',
                'total_savings' => (float) ($m->total_savings ?? 0),
            ]),
            'meta' => [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'total' => $paginator->total(),
            ],
        ]);
    }

    public function areas(Request $request): JsonResponse
    {
        $user = $request->user();
        $areaScope = $user->isFieldOfficer() ? $user->officerAreaIds() : null;

        $areas = Area::query()
            ->when($areaScope, fn ($q) => $q->whereIn('id', $areaScope))
            ->withCount('members')
            ->withSum('savingsAccounts as savings_balance', 'current_balance')
            ->withSum('loans as loans_disbursed', 'principal_amount')
            ->withSum('loans as outstanding', 'outstanding')
            ->orderBy('name')
            ->get();

        return response()->json([
            'areas' => $areas->map(fn ($a) => [
                'id' => $a->id,
                'name' => $a->name,
                'code' => $a->code,
                'members_count' => (int) $a->members_count,
                'savings_balance' => (float) ($a->savings_balance ?? 0),
                'loans_disbursed' => (float) ($a->loans_disbursed ?? 0),
                'outstanding' => (float) ($a->outstanding ?? 0),
            ]),
        ]);
    }

    public function officers(Request $request): JsonResponse
    {
        $user = $request->user();
        $isOfficer = $user->isFieldOfficer();

        $officers = User::officers()
            ->when($isOfficer, fn ($q) => $q->whereKey($user->id))
            ->withCount('members')
            ->withSum('loans as outstanding', 'outstanding')
            ->orderBy('name')
            ->get();

        return response()->json([
            'officers' => $officers->map(function ($officer) {
                $savingsCollected = (float) SavingsTransaction::where('field_officer_id', $officer->id)
                    ->where('status', 'posted')->sum('amount');
                $loanCollected = (float) LoanTransaction::where('field_officer_id', $officer->id)
                    ->where('status', 'posted')->where('type', 'repayment')->sum('amount');
                $dueToday = (float) LoanSchedule::whereHas('loan', fn ($q) => $q->where('field_officer_id', $officer->id))
                    ->whereIn('status', ['due', 'partial'])
                    ->whereDate('due_date', '<=', now()->toDateString())
                    ->selectRaw('COALESCE(SUM(CASE WHEN total > paid THEN total - paid ELSE 0 END), 0) as due_sum')
                    ->value('due_sum');

                return [
                    'id' => $officer->id,
                    'name' => $officer->name,
                    'phone' => $officer->phone ?? '',
                    'members_count' => (int) $officer->members_count,
                    'savings_collected' => $savingsCollected,
                    'loan_collected' => $loanCollected,
                    'outstanding' => (float) ($officer->outstanding ?? 0),
                    'due_today' => $dueToday,
                ];
            }),
        ]);
    }

    public function cash(Request $request): JsonResponse
    {
        $user = $request->user();
        if (! $user->hasAnyRole(['super_admin', 'admin', 'manager', 'cashier', 'accountant'])) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());

        $cashQuery = CashTransaction::posted()
            ->whereHas('register', fn ($q) => $q->whereBetween('register_date', [$dateFrom, $dateTo]));

        $agg = (clone $cashQuery)
            ->selectRaw("
                COALESCE(SUM(CASE WHEN direction = 'in' THEN amount ELSE 0 END), 0) as cash_in,
                COALESCE(SUM(CASE WHEN direction = 'out' THEN amount ELSE 0 END), 0) as cash_out
            ")
            ->first();

        $transactions = $cashQuery->orderByDesc('created_at')->limit(50)->get();

        return response()->json([
            'date_from' => $dateFrom,
            'date_to' => $dateTo,
            'summary' => [
                'cash_in' => (float) ($agg->cash_in ?? 0),
                'cash_out' => (float) ($agg->cash_out ?? 0),
                'expenses' => (float) Expense::where('status', 'posted')->whereBetween('expense_date', [$dateFrom, $dateTo])->sum('amount'),
                'income' => (float) Income::where('status', 'posted')->whereBetween('income_date', [$dateFrom, $dateTo])->sum('amount'),
            ],
            'transactions' => $transactions->map(fn ($t) => [
                'id' => $t->id,
                'txn_no' => $t->txn_no,
                'type' => $t->type,
                'direction' => $t->direction,
                'amount' => (float) $t->amount,
                'payment_method' => $t->payment_method,
                'reference' => $t->reference,
                'date' => $t->created_at?->toDateString() ?? '',
            ]),
        ]);
    }

    public function sheet(Request $request): JsonResponse
    {
        $user = $request->user();
        $areaScope = $user->isFieldOfficer() ? $user->officerAreaIds() : null;

        $month = $request->input('month', now()->format('Y-m'));
        $type = $request->input('type', 'savings') === 'loan' ? 'loan' : 'savings';
        $frequency = in_array($request->input('frequency', 'daily'), ['daily', 'weekly', 'monthly'], true)
            ? $request->input('frequency', 'daily')
            : 'daily';
        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;

        $start = Carbon::parse($month . '-01')->startOfMonth();
        $end = $start->copy()->endOfMonth();
        $daysInMonth = $end->day;

        if ($type === 'loan') {
            $txnModel = LoanTransaction::class;
            $idCol = 'loan_id';
            $types = ['repayment'];
            $accounts = Loan::with('member:id,member_no,name,mobile')
                ->whereIn('status', ['disbursed', 'active', 'overdue'])
                ->where('frequency', $frequency)
                ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
                ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
                ->orderBy('loan_no')
                ->get();
            $accountNo = fn ($a) => $a->loan_no;
        } else {
            $txnModel = SavingsTransaction::class;
            $idCol = 'savings_account_id';
            $types = ['deposit', 'account_opening'];
            $accounts = SavingsAccount::with('member:id,member_no,name,mobile')
                ->where('status', 'active')
                ->whereHas('program', fn ($q) => $q->where('frequency', $frequency))
                ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
                ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
                ->orderBy('account_no')
                ->get();
            $accountNo = fn ($a) => $a->account_no;
        }

        $raw = $txnModel::query()
            ->where('status', 'posted')
            ->whereIn('type', $types)
            ->whereBetween('txn_date', [$start, $end])
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when($user->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', $user->id)->orWhere('received_by', $user->id)))
            ->select($idCol, DB::raw('DAY(txn_date) as day'), DB::raw('COALESCE(SUM(amount),0) as amt'))
            ->groupBy($idCol, DB::raw('DAY(txn_date)'))
            ->get();

        $matrix = [];
        foreach ($raw as $r) {
            $matrix[$r->{$idCol}][(int) $r->day] = (float) $r->amt;
        }

        $grandTotal = 0.0;
        $rows = $accounts->map(function ($acc) use ($matrix, $accountNo, &$grandTotal) {
            $byDay = $matrix[$acc->id] ?? [];
            $rowTotal = (float) array_sum($byDay);
            $grandTotal += $rowTotal;

            return [
                'member_no' => $acc->member?->member_no ?? '',
                'member_name' => $acc->member?->name ?? '',
                'member_phone' => $acc->member?->mobile ?? '',
                'account_no' => $accountNo($acc),
                'row_total' => $rowTotal,
                'days_paid' => count($byDay),
                'days' => (object) $byDay,
            ];
        })->values();

        return response()->json([
            'month' => $start->format('Y-m'),
            'days_in_month' => $daysInMonth,
            'type' => $type,
            'frequency' => $frequency,
            'account_count' => $rows->count(),
            'grand_total' => $grandTotal,
            'rows' => $rows,
        ]);
    }
}
