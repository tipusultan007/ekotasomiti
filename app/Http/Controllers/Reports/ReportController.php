<?php

namespace App\Http\Controllers\Reports;

use App\Http\Controllers\Controller;
use App\Models\Area;
use App\Models\CashTransaction;
use App\Models\Expense;
use App\Models\Income;
use App\Models\Loan;
use App\Models\LoanProduct;
use App\Models\LoanSchedule;
use App\Models\LoanTransaction;
use App\Models\Member;
use App\Models\SavingsAccount;
use App\Models\SavingsProgram;
use App\Models\SavingsTransaction;
use App\Models\User;
use App\Services\PdfService;
use Illuminate\Http\Request;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class ReportController extends Controller
{
    public function __construct()
    {
        $this->middleware('can:view reports');
    }

    public function index()
    {
        return view('reports.index');
    }

    public function members(Request $request)
    {
        $areaScope = auth()->user()->isFieldOfficer() ? auth()->user()->officerAreaIds() : null;

        $query = Member::with(['area', 'fieldOfficer'])
            ->withCount('savingsAccounts')
            ->withSum('savingsAccounts as total_savings', 'current_balance');

        if ($areaScope) {
            $query->whereIn('area_id', $areaScope);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->input('status'));
        }
        if ($request->filled('area_id')) {
            $query->where('area_id', $request->input('area_id'));
        }
        if ($request->filled('date_from')) {
            $query->whereDate('membership_date', '>=', $request->input('date_from'));
        }
        if ($request->filled('date_to')) {
            $query->whereDate('membership_date', '<=', $request->input('date_to'));
        }

        if ($request->input('export') === 'csv') {
            return $this->streamCsv(
                [__('Member No'), __('Name'), __('Mobile'), __('NID'), __('Area'), __('Officer'), __('Membership Date'), __('Status'), __('Savings Balance')],
                $query->orderBy('member_no')->lazy(500),
                fn ($m) => [$m->member_no, $m->name, $m->mobile, $m->nid, $m->area?->name, $m->fieldOfficer?->name, $m->membership_date?->format('d-m-Y'), $m->status, $m->total_savings],
                'members-report'
            );
        }

        $members = $query->orderBy('member_no')->paginate(50)->withQueryString();
        $areas = $areaScope ? Area::whereIn('id', $areaScope)->orderBy('name')->get() : Area::orderBy('name')->get();

        return view('reports.members', compact('members', 'areas'));
    }

    public function savings(Request $request)
    {
        $areaScope = auth()->user()->isFieldOfficer() ? auth()->user()->officerAreaIds() : null;

        $hasDateFilter = $request->has('date_from') || $request->has('date_to');
        $allTime = $request->boolean('all_time');

        if ($allTime) {
            $dateFrom = null;
            $dateTo = null;
        } elseif ($hasDateFilter) {
            $dateFrom = $request->input('date_from');
            $dateTo = $request->input('date_to');
        } else {
            $dateFrom = now()->startOfMonth()->toDateString();
            $dateTo = now()->toDateString();
        }

        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;
        $officerId = $request->filled('officer_id') ? $request->integer('officer_id') : null;
        $programId = $request->filled('program_id') ? $request->integer('program_id') : null;
        $type = $request->input('type');

        $query = SavingsTransaction::with(['member', 'account', 'program', 'area', 'fieldOfficer'])
            ->where('status', 'posted');

        if ($areaScope) {
            $query->whereIn('area_id', $areaScope);
        }

        if (auth()->user()->isFieldOfficer()) {
            $query->where(fn ($q) => $q->where('field_officer_id', auth()->id())->orWhere('received_by', auth()->id()));
        }

        if ($type) {
            $query->where('type', $type);
        }
        if ($areaId) {
            $query->where('area_id', $areaId);
        }
        if ($officerId) {
            $query->where('field_officer_id', $officerId);
        }
        if ($programId) {
            $query->where('savings_program_id', $programId);
        }
        if ($dateFrom) {
            $query->whereDate('txn_date', '>=', $dateFrom);
        }
        if ($dateTo) {
            $query->whereDate('txn_date', '<=', $dateTo);
        }

        if ($request->input('export') === 'csv') {
            return $this->streamCsv(
                [__('Txn No'), __('Date'), __('Member'), __('Account'), __('Program'), __('Type'), __('Amount'), __('Area'), __('Officer'), __('Method')],
                $query->orderByDesc('txn_date')->orderByDesc('id')->lazy(500),
                fn ($t) => [$t->txn_no, $t->txn_date?->format('d-m-Y'), $t->member?->name, $t->account?->account_no, $t->program?->name, $t->type, $t->amount, $t->area?->name, $t->fieldOfficer?->name, $t->payment_method],
                'savings-report'
            );
        }

        // Aggregate transaction totals in SQL instead of loading all rows into memory.
        $txnAgg = (clone $query)
            ->reorder()
            ->selectRaw("
                COALESCE(SUM(CASE WHEN type IN ('deposit', 'account_opening') THEN CASE WHEN COALESCE(gross_amount, 0) > 0 THEN gross_amount ELSE amount END ELSE 0 END), 0) as total_savings,
                SUM(CASE WHEN type IN ('deposit', 'account_opening') THEN 1 ELSE 0 END) as deposit_count,
                COALESCE(SUM(CASE WHEN type = 'withdrawal' THEN amount ELSE 0 END), 0) as total_withdraw,
                SUM(CASE WHEN type = 'withdrawal' THEN 1 ELSE 0 END) as withdraw_count,
                COUNT(*) as total_count
            ")
            ->first();

        $totalSavings = (float) ($txnAgg->total_savings ?? 0);
        $depositCount = (int) ($txnAgg->deposit_count ?? 0);
        $totalWithdraw = (float) ($txnAgg->total_withdraw ?? 0);
        $withdrawCount = (int) ($txnAgg->withdraw_count ?? 0);

        $balancesQuery = SavingsAccount::active();
        if ($areaScope) {
            $balancesQuery->whereIn('area_id', $areaScope);
        }
        if ($areaId) {
            $balancesQuery->where('area_id', $areaId);
        }
        if ($officerId) {
            $balancesQuery->where('field_officer_id', $officerId);
        }
        if ($programId) {
            $balancesQuery->where('savings_program_id', $programId);
        }
        $currentSavingsTotal = (float) (clone $balancesQuery)->sum('current_balance');
        $totalActiveAccounts = (int) (clone $balancesQuery)->count();

        $areaAccountAgg = (clone $balancesQuery)
            ->selectRaw('area_id, COUNT(*) as active_accounts, COALESCE(SUM(current_balance), 0) as balance')
            ->groupBy('area_id')
            ->get()
            ->keyBy('area_id');

        $areaTxnAgg = (clone $query)
            ->reorder()
            ->selectRaw("
                area_id,
                COALESCE(SUM(CASE WHEN type IN ('deposit', 'account_opening') THEN CASE WHEN COALESCE(gross_amount, 0) > 0 THEN gross_amount ELSE amount END ELSE 0 END), 0) as total_deposits,
                COALESCE(SUM(CASE WHEN type = 'withdrawal' THEN amount ELSE 0 END), 0) as total_withdrawals
            ")
            ->groupBy('area_id')
            ->get()
            ->keyBy('area_id');

        $areasQuery = Area::query();
        if ($areaScope) {
            $areasQuery->whereIn('id', $areaScope);
        }
        if ($areaId) {
            $areasQuery->where('id', $areaId);
        }
        $allAreas = $areasQuery->orderBy('name')->get();

        $areaWise = [];
        foreach ($allAreas as $area) {
            $accRow = $areaAccountAgg->get($area->id);
            $txnRow = $areaTxnAgg->get($area->id);

            $areaActiveAccounts = (int) ($accRow->active_accounts ?? 0);
            $areaBalance = (float) ($accRow->balance ?? 0);
            $areaDeposits = (float) ($txnRow->total_deposits ?? 0);
            $areaWithdrawals = (float) ($txnRow->total_withdrawals ?? 0);

            if ($areaActiveAccounts > 0 || $areaBalance > 0 || $areaDeposits > 0 || $areaWithdrawals > 0) {
                $areaWise[] = (object) [
                    'area_id' => $area->id,
                    'area_name' => $area->name,
                    'area_code' => $area->code,
                    'active_accounts' => $areaActiveAccounts,
                    'total_deposits' => $areaDeposits,
                    'total_withdrawals' => $areaWithdrawals,
                    'balance' => $areaBalance,
                    'percentage' => $currentSavingsTotal > 0 ? round(($areaBalance / $currentSavingsTotal) * 100, 1) : 0,
                ];
            }
        }

        $summary = [
            'total_savings' => $totalSavings,
            'deposit_count' => $depositCount,
            'total_withdraw' => $totalWithdraw,
            'withdraw_count' => $withdrawCount,
            'current_savings_total' => $currentSavingsTotal,
            'active_accounts' => $totalActiveAccounts,
            'net_savings' => $totalSavings - $totalWithdraw,
            'count' => (int) ($txnAgg->total_count ?? 0),
        ];

        $transactions = collect();
        $balances = collect();

        $areas = $areaScope ? Area::whereIn('id', $areaScope)->orderBy('name')->get() : Area::orderBy('name')->get();
        $officers = auth()->user()->isFieldOfficer() ? User::where('id', auth()->id())->get() : User::officers()->active()->orderBy('name')->get();
        $programs = SavingsProgram::orderBy('name')->get();

        $orgName = \App\Models\Setting::get('org_name', config('app.name'));
        $orgAddress = \App\Models\Setting::get('org_address', '');
        $orgPhone = \App\Models\Setting::get('org_phone', '');
        $orgEmail = \App\Models\Setting::get('org_email', '');

        return view('reports.savings', compact(
            'transactions', 'summary', 'areaWise', 'balances', 'areas', 'officers', 'programs',
            'dateFrom', 'dateTo', 'areaId', 'officerId', 'programId', 'type',
            'orgName', 'orgAddress', 'orgPhone', 'orgEmail'
        ));
    }

    public function loans(Request $request)
    {
        $areaScope = auth()->user()->isFieldOfficer() ? auth()->user()->officerAreaIds() : null;

        $hasDateFilter = $request->has('date_from') || $request->has('date_to');
        $allTime = $request->boolean('all_time');

        if ($allTime) {
            $dateFrom = null;
            $dateTo = null;
        } elseif ($hasDateFilter) {
            $dateFrom = $request->input('date_from');
            $dateTo = $request->input('date_to');
        } else {
            $dateFrom = now()->startOfMonth()->toDateString();
            $dateTo = now()->toDateString();
        }

        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;
        $productId = $request->filled('product_id') ? $request->integer('product_id') : null;
        $officerId = $request->filled('officer_id') ? $request->integer('officer_id') : null;
        $status = $request->input('status');

        $disbursedQuery = Loan::with(['member', 'product', 'area', 'fieldOfficer'])
            ->whereNotIn('status', ['cancelled', 'rejected']);

        if ($areaScope) {
            $disbursedQuery->whereIn('area_id', $areaScope);
        }
        if ($areaId) {
            $disbursedQuery->where('area_id', $areaId);
        }
        if ($productId) {
            $disbursedQuery->where('loan_product_id', $productId);
        }
        if ($officerId) {
            $disbursedQuery->where('field_officer_id', $officerId);
        }
        if ($status) {
            $disbursedQuery->where('status', $status);
        }
        if ($dateFrom) {
            $disbursedQuery->whereDate('disbursement_date', '>=', $dateFrom);
        }
        if ($dateTo) {
            $disbursedQuery->whereDate('disbursement_date', '<=', $dateTo);
        }

        if ($request->input('export') === 'csv') {
            $exportQuery = (clone $disbursedQuery)->exists()
                ? $disbursedQuery->orderByDesc('disbursement_date')
                : $activeLoansQuery->orderBy('loan_no');

            return $this->streamCsv(
                [__('Loan No'), __('Member'), __('Product'), __('Principal'), __('Interest Rate'), __('Term'), __('Installment'), __('Total Payable'), __('Repaid Principal'), __('Outstanding'), __('Status'), __('Disbursement')],
                $exportQuery->lazy(500),
                fn ($l) => [$l->loan_no, $l->member?->name, $l->product?->name, $l->principal_amount, $l->interest_rate, $l->term, $l->installment_amount, $l->total_payable, $l->repaid_principal ?? 0, $l->outstanding, $l->status, $l->disbursement_date?->format('d-m-Y')],
                'loans-report'
            );
        }

        $disbAgg = (clone $disbursedQuery)
            ->selectRaw('COALESCE(SUM(principal_amount), 0) as total_provide, COUNT(*) as provided_count')
            ->first();
        $totalLoanProvide = (float) ($disbAgg->total_provide ?? 0);
        $loansProvidedCount = (int) ($disbAgg->provided_count ?? 0);

        $disbByArea = (clone $disbursedQuery)
            ->selectRaw('area_id, COALESCE(SUM(principal_amount), 0) as loan_provided')
            ->groupBy('area_id')
            ->pluck('loan_provided', 'area_id');

        $collectionsQuery = LoanTransaction::where('status', 'posted')->where('type', 'repayment');
        if ($areaScope) {
            $collectionsQuery->whereIn('area_id', $areaScope);
        }
        if ($areaId) {
            $collectionsQuery->where('area_id', $areaId);
        }
        if ($officerId) {
            $collectionsQuery->where('field_officer_id', $officerId);
        }
        if ($dateFrom) {
            $collectionsQuery->whereDate('txn_date', '>=', $dateFrom);
        }
        if ($dateTo) {
            $collectionsQuery->whereDate('txn_date', '<=', $dateTo);
        }
        if ($productId || $status) {
            $collectionsQuery->whereHas('loan', function ($lq) use ($productId, $status) {
                if ($productId) $lq->where('loan_product_id', $productId);
                if ($status) $lq->where('status', $status);
            });
        }

        $collAgg = (clone $collectionsQuery)
            ->selectRaw('COALESCE(SUM(amount), 0) as total_coll, COALESCE(SUM(principal_paid), 0) as principal_coll, COALESCE(SUM(interest_paid), 0) as interest_earned, COALESCE(SUM(late_fee), 0) as late_fee_earned, COUNT(*) as coll_count')
            ->first();
        $totalLoanCollection = (float) ($collAgg->total_coll ?? 0);
        $principalCollected = (float) ($collAgg->principal_coll ?? 0);
        $interestEarned = (float) ($collAgg->interest_earned ?? 0);
        $lateFeeEarned = (float) ($collAgg->late_fee_earned ?? 0);
        $collectionCount = (int) ($collAgg->coll_count ?? 0);

        $collByArea = (clone $collectionsQuery)
            ->selectRaw('area_id, COALESCE(SUM(amount), 0) as loan_collection, COALESCE(SUM(interest_paid), 0) as interest_earned')
            ->groupBy('area_id')
            ->get()
            ->keyBy('area_id');

        $activeLoansQuery = Loan::whereIn('status', ['disbursed', 'active', 'overdue']);

        if ($areaScope) {
            $activeLoansQuery->whereIn('area_id', $areaScope);
        }
        if ($areaId) {
            $activeLoansQuery->where('area_id', $areaId);
        }
        if ($productId) {
            $activeLoansQuery->where('loan_product_id', $productId);
        }
        if ($officerId) {
            $activeLoansQuery->where('field_officer_id', $officerId);
        }
        if ($status && in_array($status, ['disbursed', 'active', 'overdue'])) {
            $activeLoansQuery->where('status', $status);
        }

        $activeByArea = (clone $activeLoansQuery)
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
            ->when($productId, fn ($q) => $q->where('loans.loan_product_id', $productId))
            ->when($officerId, fn ($q) => $q->where('loans.field_officer_id', $officerId))
            ->when($status && in_array($status, ['disbursed', 'active', 'overdue']), fn ($q) => $q->where('loans.status', $status))
            ->selectRaw('loans.area_id, COALESCE(SUM(CASE WHEN loan_schedules.total > loan_schedules.paid THEN loan_schedules.total - loan_schedules.paid ELSE 0 END), 0) as overdue_amount')
            ->groupBy('loans.area_id')
            ->pluck('overdue_amount', 'area_id');

        $totalLoanBalance = (float) $activeByArea->sum('loan_balance');
        $totalOverdue = (float) $overdueByArea->sum();
        $activeLoansCount = (int) $activeByArea->sum('active_loans');

        $areasQuery = Area::query();
        if ($areaScope) {
            $areasQuery->whereIn('id', $areaScope);
        }
        if ($areaId) {
            $areasQuery->where('id', $areaId);
        }
        $allAreas = $areasQuery->orderBy('name')->get();

        $areaWise = [];
        foreach ($allAreas as $area) {
            $activeRow = $activeByArea->get($area->id);
            $collRow = $collByArea->get($area->id);

            $areaActiveCount = (int) ($activeRow->active_loans ?? 0);
            $areaBalance = (float) ($activeRow->loan_balance ?? 0);
            $areaOverdue = (float) ($overdueByArea[$area->id] ?? 0);
            $areaDisbursed = (float) ($disbByArea[$area->id] ?? 0);
            $areaColl = (float) ($collRow->loan_collection ?? 0);
            $areaInterest = (float) ($collRow->interest_earned ?? 0);

            if ($areaActiveCount > 0 || $areaBalance > 0 || $areaDisbursed > 0 || $areaColl > 0) {
                $areaWise[] = (object) [
                    'area_id' => $area->id,
                    'area_name' => $area->name,
                    'area_code' => $area->code,
                    'active_loans' => $areaActiveCount,
                    'loan_provided' => $areaDisbursed,
                    'loan_collection' => $areaColl,
                    'interest_earned' => $areaInterest,
                    'loan_balance' => $areaBalance,
                    'overdue' => $areaOverdue,
                    'percentage' => $totalLoanBalance > 0 ? round(($areaBalance / $totalLoanBalance) * 100, 1) : 0,
                ];
            }
        }

        $loans = collect();

        $summary = [
            'total_loan_provide' => $totalLoanProvide,
            'loans_provided_count' => $loansProvidedCount,
            'loan_collection' => $totalLoanCollection,
            'principal_collected' => $principalCollected,
            'collection_count' => $collectionCount,
            'interest_earned' => $interestEarned,
            'late_fee_earned' => $lateFeeEarned,
            'loan_balance' => $totalLoanBalance,
            'active_loans_count' => $activeLoansCount,
            'overdue_amount' => $totalOverdue,
        ];

        $products = LoanProduct::orderBy('name')->get();
        $areas = $areaScope ? Area::whereIn('id', $areaScope)->orderBy('name')->get() : Area::orderBy('name')->get();
        $officers = auth()->user()->isFieldOfficer() ? User::where('id', auth()->id())->get() : User::officers()->active()->orderBy('name')->get();

        $orgName = \App\Models\Setting::get('org_name', config('app.name'));
        $orgAddress = \App\Models\Setting::get('org_address', '');
        $orgPhone = \App\Models\Setting::get('org_phone', '');
        $orgEmail = \App\Models\Setting::get('org_email', '');

        return view('reports.loans', compact(
            'loans', 'summary', 'areaWise', 'products', 'areas', 'officers',
            'dateFrom', 'dateTo', 'areaId', 'productId', 'officerId', 'status',
            'orgName', 'orgAddress', 'orgPhone', 'orgEmail'
        ));
    }

    public function collections(Request $request)
    {
        $areaScope = auth()->user()->isFieldOfficer() ? auth()->user()->officerAreaIds() : null;

        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());
        $type = $request->input('type');

        $savingsBase = SavingsTransaction::query()
            ->where('status', 'posted')
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->when($request->filled('area_id'), fn ($q) => $q->where('area_id', $request->input('area_id')))
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', auth()->id())->orWhere('received_by', auth()->id())))
            ->when($request->filled('officer_id'), fn ($q) => $q->where('field_officer_id', $request->input('officer_id')));

        $loanBase = LoanTransaction::query()
            ->where('status', 'posted')
            ->where('type', 'repayment')
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->when($request->filled('area_id'), fn ($q) => $q->where('area_id', $request->input('area_id')))
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', auth()->id())->orWhere('received_by', auth()->id())))
            ->when($request->filled('officer_id'), fn ($q) => $q->where('field_officer_id', $request->input('officer_id')));

        if ($request->input('export') === 'csv') {
            $streams = [];
            if (! $type || $type === 'savings') {
                $streams[] = (clone $savingsBase)->with(['member:id,name', 'area:id,name', 'fieldOfficer:id,name'])->orderByDesc('txn_date')->lazy(500);
            }
            if (! $type || $type === 'loan') {
                $streams[] = (clone $loanBase)->with(['member:id,name', 'area:id,name', 'fieldOfficer:id,name'])->orderByDesc('txn_date')->lazy(500);
            }

            $merged = (function () use ($streams) {
                foreach ($streams as $stream) {
                    foreach ($stream as $row) {
                        yield $row;
                    }
                }
            })();

            return $this->streamCsv(
                [__('Date'), __('Type'), __('Member'), __('Reference'), __('Amount'), __('Area'), __('Officer')],
                $merged,
                fn ($t) => [
                    $t->txn_date?->format('d-m-Y'),
                    $t instanceof SavingsTransaction ? 'savings' : 'loan',
                    $t->member?->name,
                    $t->txn_no,
                    $t->amount,
                    $t->area?->name,
                    $t->fieldOfficer?->name,
                ],
                'collections-report'
            );
        }

        $savingsTotal = (! $type || $type === 'savings') ? (float) (clone $savingsBase)->sum('amount') : 0.0;
        $loanAgg = (! $type || $type === 'loan')
            ? (clone $loanBase)->selectRaw('COALESCE(SUM(principal_paid),0) as principal_total, COALESCE(SUM(interest_paid),0) as interest_total, COALESCE(SUM(late_fee),0) as late_total')->first()
            : null;

        $principalTotal = (float) ($loanAgg->principal_total ?? 0);
        $interestTotal = (float) ($loanAgg->interest_total ?? 0);
        $lateTotal = (float) ($loanAgg->late_total ?? 0);

        $summary = [
            'savings' => $savingsTotal,
            'loan_principal' => $principalTotal,
            'loan_interest' => $interestTotal,
            'late_fees' => $lateTotal,
            'total' => $savingsTotal + $principalTotal + $interestTotal + $lateTotal,
        ];

        $savingsSelect = (clone $savingsBase)->selectRaw("id, txn_date, 'savings' as c_type, member_id, txn_no as reference, amount, area_id, field_officer_id");
        $loanSelect = (clone $loanBase)->selectRaw("id, txn_date, 'loan' as c_type, member_id, txn_no as reference, amount, area_id, field_officer_id");

        if ($type === 'savings') {
            $unionQuery = DB::query()->fromSub($savingsSelect, 'c');
        } elseif ($type === 'loan') {
            $unionQuery = DB::query()->fromSub($loanSelect, 'c');
        } else {
            $unionQuery = DB::query()->fromSub($savingsSelect->unionAll($loanSelect), 'c');
        }

        $collections = $unionQuery->orderByDesc('txn_date')->orderByDesc('id')->paginate(50)->withQueryString();

        $pageItems = collect($collections->items());
        $membersById = Member::whereIn('id', $pageItems->pluck('member_id')->filter()->unique())->get()->keyBy('id');
        $areasById = Area::whereIn('id', $pageItems->pluck('area_id')->filter()->unique())->get()->keyBy('id');
        $officersById = User::whereIn('id', $pageItems->pluck('field_officer_id')->filter()->unique())->get()->keyBy('id');

        $collections->setCollection($pageItems->map(fn ($r) => (object) [
            'date' => $r->txn_date ? Carbon::parse($r->txn_date) : null,
            'type' => $r->c_type,
            'member' => $membersById->get($r->member_id),
            'reference' => $r->reference,
            'amount' => (float) $r->amount,
            'area' => $areasById->get($r->area_id),
            'officer' => $officersById->get($r->field_officer_id),
        ]));

        $areas = $areaScope ? Area::whereIn('id', $areaScope)->orderBy('name')->get() : Area::orderBy('name')->get();
        $officers = auth()->user()->isFieldOfficer() ? User::where('id', auth()->id())->get() : User::officers()->active()->orderBy('name')->get();

        return view('reports.collections', compact('collections', 'summary', 'areas', 'officers', 'dateFrom', 'dateTo'));
    }

    public function cash(Request $request)
    {
        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());

        $cashQuery = CashTransaction::posted()
            ->with(['creator', 'fieldOfficer'])
            ->whereHas('register', fn ($q) => $q->whereBetween('register_date', [$dateFrom, $dateTo]))
            ->orderBy('created_at');

        if ($request->input('export') === 'csv') {
            return $this->streamCsv(
                [__('Txn No'), __('Date'), __('Type'), __('Direction'), __('Amount'), __('Method'), __('Reference'), __('Notes'), __('Recorded By')],
                $cashQuery->lazy(500),
                fn ($t) => [$t->txn_no, $t->created_at?->format('d-m-Y'), $t->type, $t->direction, $t->amount, $t->payment_method, $t->reference, $t->notes, $t->creator?->name],
                'cash-transactions-report'
            );
        }

        $cashAgg = (clone $cashQuery)
            ->reorder()
            ->selectRaw("
                COALESCE(SUM(CASE WHEN direction = 'in' THEN amount ELSE 0 END), 0) as cash_in,
                COALESCE(SUM(CASE WHEN direction = 'out' THEN amount ELSE 0 END), 0) as cash_out
            ")
            ->first();

        $summary = [
            'cash_in' => (float) ($cashAgg->cash_in ?? 0),
            'cash_out' => (float) ($cashAgg->cash_out ?? 0),
            'expenses' => Expense::where('status', 'posted')->whereBetween('expense_date', [$dateFrom, $dateTo])->sum('amount'),
            'income' => Income::where('status', 'posted')->whereBetween('income_date', [$dateFrom, $dateTo])->sum('amount'),
        ];

        $transactions = $cashQuery->paginate(50)->withQueryString();

        return view('reports.cash', compact('transactions', 'summary', 'dateFrom', 'dateTo'));
    }

    public function areas(Request $request)
    {
        $areas = Area::withCount('members')
            ->withSum('savingsAccounts as savings_balance', 'current_balance')
            ->withSum('loans as loans_disbursed', 'principal_amount')
            ->withSum('loans as outstanding', 'outstanding')
            ->orderBy('name')
            ->get();

        if ($request->input('export') === 'csv') {
            return $this->csv([__('Area'), __('Code'), __('Members'), __('Savings Balance'), __('Loans Disbursed'), __('Outstanding')],
                $areas->map(fn ($a) => [$a->name, $a->code, $a->members_count, $a->savings_balance, $a->loans_disbursed, $a->outstanding]),
                'areas-report');
        }

        return view('reports.areas', compact('areas'));
    }

    public function officers(Request $request)
    {
        $officers = User::officers()
            ->with('areas')
            ->withCount('members')
            ->withSum('loans as outstanding', 'outstanding')
            ->orderBy('name')
            ->get();

        foreach ($officers as $officer) {
            $officer->savings_collected = SavingsTransaction::where('field_officer_id', $officer->id)
                ->where('status', 'posted')->sum('amount');
            $officer->loan_collected = LoanTransaction::where('field_officer_id', $officer->id)
                ->where('status', 'posted')->where('type', 'repayment')->sum('amount');
            $officer->due_today = (float) LoanSchedule::whereHas('loan', fn ($q) => $q->where('field_officer_id', $officer->id))
                ->whereIn('status', ['due', 'partial'])
                ->whereDate('due_date', '<=', now()->toDateString())
                ->selectRaw('COALESCE(SUM(CASE WHEN total > paid THEN total - paid ELSE 0 END), 0) as due_sum')
                ->value('due_sum');
        }

        if ($request->input('export') === 'csv') {
            return $this->csv([__('Officer'), __('Email'), __('Phone'), __('Members'), __('Savings Collected'), __('Loan Collected'), __('Outstanding'), __('Due Today')],
                $officers->map(fn ($o) => [$o->name, $o->email, $o->phone, $o->members_count, $o->savings_collected, $o->loan_collected, $o->outstanding, $o->due_today]),
                'officers-report');
        }

        return view('reports.officers', compact('officers'));
    }

    public function summary(Request $request)
    {
        $data = $this->buildSummary($request);

        return view('reports.summary', $data);
    }

    public function summaryPdf(Request $request)
    {
        $data = $this->buildSummary($request);

        return PdfService::streamView('reports.summary_pdf', $data, 'financial-summary-' . $request->input('date_from', 'report') . '-' . $request->input('date_to', '') . '.pdf');
    }

    public function sheet(Request $request)
    {
        $data = $this->buildSheet($request);

        return view('reports.sheet', $data);
    }

    public function sheetPdf(Request $request)
    {
        $data = $this->buildSheet($request);

        return PdfService::streamView('reports.sheet_pdf', $data, 'monthly-sheet-' . ($data['month'] ?? 'report') . '.pdf', 'A4', 'L');
    }

    protected function buildSheet(Request $request): array
    {
        $areaScope = auth()->user()->isFieldOfficer() ? auth()->user()->officerAreaIds() : null;

        $month = $request->input('month', now()->format('Y-m'));
        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;
        $officerId = $request->filled('officer_id') ? $request->integer('officer_id') : null;
        $type = $request->input('type', 'savings'); // savings | loan
        $frequency = $request->input('frequency', 'daily'); // daily | weekly | monthly

        $start = Carbon::parse($month . '-01')->startOfMonth();
        $end = $start->copy()->endOfMonth();
        $daysInMonth = $end->day;

        if ($type === 'loan') {
            $txnModel = LoanTransaction::class;
            $idCol = 'loan_id';
            $types = ['repayment'];
            $accounts = Loan::with('member')
                ->whereIn('status', ['disbursed', 'active', 'overdue'])
                ->where('frequency', $frequency)
                ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
                ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
                ->when($officerId, fn ($q) => $q->where('field_officer_id', $officerId))
                ->orderBy('loan_no')
                ->get();
            $accountNo = fn ($a) => $a->loan_no;
        } else {
            $txnModel = SavingsTransaction::class;
            $idCol = 'savings_account_id';
            $types = ['deposit', 'account_opening'];
            $accounts = SavingsAccount::with('member')
                ->where('status', 'active')
                ->whereHas('program', fn ($q) => $q->where('frequency', $frequency))
                ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
                ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
                ->when($officerId, fn ($q) => $q->where('field_officer_id', $officerId))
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
            ->when($officerId, fn ($q) => $q->where('field_officer_id', $officerId))
            ->select($idCol, DB::raw('DAY(txn_date) as day'), DB::raw('COALESCE(SUM(amount),0) as amt'))
            ->groupBy($idCol, DB::raw('DAY(txn_date)'))
            ->get();

        $matrix = [];
        foreach ($raw as $r) {
            $matrix[$r->{$idCol}][$r->day] = (float) $r->amt;
        }

        $rows = $accounts->map(function ($acc) use ($matrix, $daysInMonth, $accountNo) {
            $byDay = $matrix[$acc->id] ?? [];
            $cells = [];
            $rowTotal = 0;
            for ($d = 1; $d <= $daysInMonth; $d++) {
                $v = $byDay[$d] ?? 0;
                $cells[$d] = $v;
                $rowTotal += $v;
            }

            return (object) [
                'member_no' => $acc->member?->member_no,
                'member_name' => $acc->member?->name,
                'member_phone' => $acc->member?->mobile,
                'account_no' => $accountNo($acc),
                'cells' => $cells,
                'row_total' => $rowTotal,
            ];
        });

        $columnTotals = [];
        $grandTotal = 0;
        for ($d = 1; $d <= $daysInMonth; $d++) {
            $sum = 0;
            foreach ($rows as $row) {
                $sum += $row->cells[$d];
            }
            $columnTotals[$d] = $sum;
            $grandTotal += $sum;
        }

        $areas = $areaScope ? Area::whereIn('id', $areaScope)->orderBy('name')->get() : Area::orderBy('name')->get();
        $officers = auth()->user()->isFieldOfficer() ? User::where('id', auth()->id())->get() : User::officers()->active()->orderBy('name')->get();

        $orgName = \App\Models\Setting::get('org_name', config('app.name'));
        $orgAddress = \App\Models\Setting::get('org_address', '');
        $orgPhone = \App\Models\Setting::get('org_phone', '');
        $monthLabel = $start->format('F-Y');

        return compact(
            'rows', 'columnTotals', 'grandTotal', 'daysInMonth', 'month', 'monthLabel', 'type', 'frequency', 'areas', 'officers',
            'areaId', 'officerId', 'start', 'end', 'orgName', 'orgAddress', 'orgPhone'
        );
    }

    protected function buildSummary(Request $request): array
    {
        $areaScope = auth()->user()->isFieldOfficer() ? auth()->user()->officerAreaIds() : null;

        $dateFrom = $request->input('date_from', now()->startOfMonth()->toDateString());
        $dateTo = $request->input('date_to', now()->toDateString());
        $areaId = $request->filled('area_id') ? $request->integer('area_id') : null;
        $officerId = $request->filled('officer_id') ? $request->integer('officer_id') : null;
        $programId = $request->filled('savings_program_id') ? $request->integer('savings_program_id') : null;
        $productId = $request->filled('loan_product_id') ? $request->integer('loan_product_id') : null;

        $cacheKey = 'reports.summary.' . now()->toDateString() . '.' . md5(json_encode([
            $areaScope ? auth()->id() : 'all',
            $dateFrom, $dateTo, $areaId, $officerId, $programId, $productId,
        ]));

        [$summary, $savingsByProgram, $loanByProduct] = Cache::remember($cacheKey, now()->addMinutes(5), function () use ($areaId, $officerId, $programId, $productId, $areaScope, $dateFrom, $dateTo) {

        $savingsQuery = function () use ($areaId, $officerId, $programId, $areaScope) {
            return SavingsTransaction::query()->where('status', 'posted')
                ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
                ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
                ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', auth()->id())->orWhere('received_by', auth()->id())))
                ->when($officerId, fn ($q) => $q->where('field_officer_id', $officerId))
                ->when($programId, fn ($q) => $q->where('savings_program_id', $programId));
        };

        $loanQuery = function () use ($areaId, $officerId, $productId, $areaScope) {
            return Loan::query()
                ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
                ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
                ->when($officerId, fn ($q) => $q->where('field_officer_id', $officerId))
                ->when($productId, fn ($q) => $q->where('loan_product_id', $productId));
        };

        $collection = (clone $savingsQuery())
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->sum('amount');

        $withdrawn = (clone $savingsQuery())
            ->where('type', 'withdrawal')
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->sum('amount');

        $balanceAsOfEnd = (clone $savingsQuery())
            ->whereDate('txn_date', '<=', $dateTo)
            ->whereIn('type', ['deposit', 'account_opening', 'withdrawal'])
            ->selectRaw("COALESCE(SUM(CASE WHEN type IN ('deposit','account_opening') THEN amount ELSE -amount END),0) as bal")
            ->value('bal');

        $loanProvided = (clone $loanQuery())
            ->whereBetween('disbursement_date', [$dateFrom, $dateTo])
            ->sum('principal_amount');

        $loanPaid = LoanTransaction::query()
            ->where('status', 'posted')->where('type', 'repayment')
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->when($areaScope, fn ($q) => $q->whereIn('area_id', $areaScope))
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('field_officer_id', auth()->id())->orWhere('received_by', auth()->id())))
            ->when($officerId, fn ($q) => $q->where('field_officer_id', $officerId))
            ->when($productId, fn ($q) => $q->whereHas('loan', fn ($l) => $l->where('loan_product_id', $productId)))
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->sum('amount');

        $loanRemain = (clone $loanQuery())
            ->whereIn('status', ['disbursed', 'active', 'overdue'])
            ->whereDate('disbursement_date', '<=', $dateTo)
            ->selectRaw("COALESCE(SUM(principal_amount - (SELECT COALESCE(SUM(principal_paid),0) FROM loan_transactions lt WHERE lt.loan_id = loans.id AND lt.status = 'posted' AND lt.type = 'repayment')),0) as rem")
            ->value('rem');

        $summary = [
            'collection' => (float) $collection,
            'withdrawn' => (float) $withdrawn,
            'net_savings' => (float) $collection - (float) $withdrawn,
            'balance_as_of_end' => (float) $balanceAsOfEnd,
            'loan_provided' => (float) $loanProvided,
            'loan_paid' => (float) $loanPaid,
            'loan_remain' => (float) $loanRemain,
        ];

        $savingsByProgram = (clone $savingsQuery())
            ->whereBetween('txn_date', [$dateFrom, $dateTo])
            ->whereIn('type', ['deposit', 'account_opening', 'withdrawal'])
            ->select('savings_program_id')
            ->selectRaw("COALESCE(SUM(CASE WHEN type IN ('deposit','account_opening') THEN amount ELSE 0 END),0) as collected")
            ->selectRaw("COALESCE(SUM(CASE WHEN type = 'withdrawal' THEN amount ELSE 0 END),0) as withdrawn")
            ->groupBy('savings_program_id')
            ->with('program:id,name')
            ->orderByDesc(DB::raw('collected'))
            ->get();

        $loanByProduct = (clone $loanQuery())
            ->whereBetween('disbursement_date', [$dateFrom, $dateTo])
            ->select('loan_product_id', DB::raw('COALESCE(SUM(principal_amount),0) as provided'))
            ->groupBy('loan_product_id')
            ->with('product:id,name')
            ->orderByDesc(DB::raw('provided'))
            ->get();

        $repaidByProduct = LoanTransaction::query()
            ->where('loan_transactions.status', 'posted')->where('loan_transactions.type', 'repayment')
            ->when($areaId, fn ($q) => $q->where('loan_transactions.area_id', $areaId))
            ->when($areaScope, fn ($q) => $q->whereIn('loan_transactions.area_id', $areaScope))
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->where(fn ($sq) => $sq->where('loan_transactions.field_officer_id', auth()->id())->orWhere('loan_transactions.received_by', auth()->id())))
            ->when($officerId, fn ($q) => $q->where('loan_transactions.field_officer_id', $officerId))
            ->whereBetween('loan_transactions.txn_date', [$dateFrom, $dateTo])
            ->join('loans', 'loans.id', '=', 'loan_transactions.loan_id')
            ->when($productId, fn ($q) => $q->where('loans.loan_product_id', $productId))
            ->select('loans.loan_product_id', DB::raw('COALESCE(SUM(loan_transactions.amount),0) as repaid'))
            ->groupBy('loans.loan_product_id')
            ->pluck('repaid', 'loan_product_id');

        foreach ($loanByProduct as $row) {
            $row->repaid = (float) ($repaidByProduct[$row->loan_product_id] ?? 0);
        }

        return [$summary, $savingsByProgram, $loanByProduct];
        });

        $areas = $areaScope ? Area::whereIn('id', $areaScope)->orderBy('name')->get() : Area::orderBy('name')->get();
        $officers = auth()->user()->isFieldOfficer() ? User::where('id', auth()->id())->get() : User::officers()->active()->orderBy('name')->get();
        $programs = SavingsProgram::orderBy('name')->get();
        $products = LoanProduct::orderBy('name')->get();

        return compact(
            'summary', 'savingsByProgram', 'loanByProduct', 'areas', 'officers', 'programs', 'products',
            'dateFrom', 'dateTo', 'areaId', 'officerId', 'programId', 'productId'
        );
    }

    public function export(Request $request)
    {
        $report = $request->input('report');

        return match ($report) {
            'members' => $this->members($request->merge(['export' => 'csv'])),
            'savings' => $this->savings($request->merge(['export' => 'csv'])),
            'loans' => $this->loans($request->merge(['export' => 'csv'])),
            'collections' => $this->collections($request->merge(['export' => 'csv'])),
            'cash' => $this->cash($request->merge(['export' => 'csv'])),
            'areas' => $this->areas($request->merge(['export' => 'csv'])),
            'officers' => $this->officers($request->merge(['export' => 'csv'])),
            default => back()->with('error', __('Unknown report type.')),
        };
    }

    protected function streamCsv(array $headers, iterable $rows, callable $map, string $filename)
    {
        $filename = Str::slug($filename) . '-' . now()->format('YmdHis') . '.csv';

        return response()->streamDownload(function () use ($headers, $rows, $map) {
            $handle = fopen('php://output', 'w');
            fputcsv($handle, $headers);
            foreach ($rows as $row) {
                fputcsv($handle, (array) $map($row));
            }
            fclose($handle);
        }, $filename, ['Content-Type' => 'text/csv']);
    }

    protected function csv(array $headers, \Illuminate\Support\Collection $rows, string $filename)
    {
        $filename = Str::slug($filename) . '-' . now()->format('YmdHis') . '.csv';

        return response()->streamDownload(function () use ($headers, $rows) {
            $handle = fopen('php://output', 'w');
            fputcsv($handle, $headers);
            foreach ($rows as $row) {
                fputcsv($handle, (array) $row);
            }
            fclose($handle);
        }, $filename, ['Content-Type' => 'text/csv']);
    }
}