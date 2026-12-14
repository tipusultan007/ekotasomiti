<?php

namespace App\Http\Controllers\Collection;

use App\Http\Controllers\Controller;
use App\Models\Area;
use App\Models\AuditLog;
use App\Models\Loan;
use App\Models\LoanTransaction;
use App\Models\SavingsAccount;
use App\Models\SavingsTransaction;
use App\Models\User;
use App\Services\CollectionSheetService;
use App\Services\LoanRepaymentService;
use App\Services\SavingsTransactionService;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

class CollectionController extends Controller
{
    protected const FREQUENCIES = CollectionSheetService::FREQUENCIES;

    public function __construct(protected CollectionSheetService $sheetService)
    {
    }

    public function savingsSheet(Request $request, string $frequency)
    {
        $this->authorize('make deposits');
        $this->assertFrequency($frequency);

        $date = $request->input('date', now()->toDateString());
        $officer = auth()->user();

        $accounts = $this->savingsQuery($request, $frequency, $date)->get();

        $rows = $accounts->map(fn ($account) => $this->sheetService->buildSavingsRow($account, $date));

        $transactions = $this->savingsTransactions($request, $frequency, $date);

        $totals = [
            'expected' => $rows->sum('expected'),
            'collected' => $rows->sum('collected'),
            'fund' => (float) $transactions->sum('fund_amount'),
            'month_fund' => $rows->sum('fund'),
            'today_fund' => (float) $transactions->sum('fund_amount'),
            'net_savings' => $rows->sum('net_savings'),
            'due' => $rows->sum('due'),
            'overdue' => $rows->sum('overdue'),
            'collectedCount' => $rows->where('status', '!=', 'due')->count(),
        ];

        $view = auth()->user()->isFieldOfficer() ? 'collection.officer.savings' : 'collection.savings';

        return view($view, [
            'rows' => $rows,
            'totals' => $totals,
            'date' => $date,
            'frequency' => $frequency,
            'areas' => auth()->user()->isFieldOfficer()
                ? Area::whereIn('id', auth()->user()->officerAreaIds())->orderBy('name')->get()
                : Area::orderBy('name')->get(),
            'officer' => auth()->user(),
            'accountOptions' => $this->savingsAccountOptions($frequency, $request->input('area_id') ? (int) $request->input('area_id') : null),
            'selectedAccount' => $request->filled('account_id') ? SavingsAccount::find($request->input('account_id')) : null,
            'transactions' => $transactions,
        ]);
    }

    public function savingsList(Request $request)
    {
        $this->authorize('make deposits');

        $frequency = $request->input('frequency', $request->input('tab', 'daily'));
        if (! in_array($frequency, ['daily', 'weekly', 'monthly', 'all'], true)) {
            $frequency = 'daily';
        }

        $query = SavingsTransaction::with(['member', 'account.program', 'account.area', 'area', 'fieldOfficer', 'receiver', 'fundTransaction'])
            ->whereIn('type', ['deposit', 'account_opening'])
            ->where('status', 'posted');

        if ($frequency !== 'all') {
            $query->whereHas('account.program', fn ($q) => $q->where('frequency', $frequency));
        }

        if (auth()->user()->isFieldOfficer()) {
            $query->where(function ($q) {
                $q->where('field_officer_id', auth()->id())
                    ->orWhere('received_by', auth()->id());
            });
        }

        if ($request->filled('member')) {
            $term = trim($request->input('member'));
            $query->where(function ($w) use ($term) {
                $w->whereHas('member', fn ($q) => $q->where('name', 'like', "%{$term}%")->orWhere('mobile', 'like', "%{$term}%"))
                    ->orWhereHas('account', fn ($q) => $q->whereAccountNo($term));
            });
        }

        if ($request->filled('account_no')) {
            $accNo = trim($request->input('account_no'));
            $query->whereHas('account', fn ($q) => $q->whereAccountNo($accNo));
        }

        if ($request->filled('field_officer_id')) {
            $query->where('field_officer_id', $request->input('field_officer_id'));
        }

        if ($request->filled('area_id')) {
            $areaId = $request->input('area_id');
            $query->where(function ($q) use ($areaId) {
                $q->where('area_id', $areaId)
                    ->orWhereHas('account', fn ($sq) => $sq->where('area_id', $areaId));
            });
        }

        if ($request->filled('date_from')) {
            $query->whereDate('txn_date', '>=', $request->input('date_from'));
        }
        if ($request->filled('date_to')) {
            $query->whereDate('txn_date', '<=', $request->input('date_to'));
        }

        $summaryQuery = clone $query;
        $totalCollected = (float) $summaryQuery->sum(DB::raw('COALESCE(gross_amount, amount + fund_amount)'));
        $totalNetSavings = (float) $summaryQuery->sum('amount');
        $totalFund = (float) $summaryQuery->sum('fund_amount');
        $totalCount = $summaryQuery->count();

        $transactions = $query->orderByDesc('txn_date')->orderByDesc('id')->paginate(20)->withQueryString();

        $areas = auth()->user()->isFieldOfficer()
            ? Area::whereIn('id', auth()->user()->officerAreaIds())->orderBy('name')->get()
            : Area::orderBy('name')->get();

        $officers = User::whereHas('roles', fn ($q) => $q->whereIn('name', ['field_officer', 'admin', 'super_admin', 'manager']))->inMyAreas()->orderBy('name')->get();

        $accountOptions = SavingsAccount::with(['member', 'program', 'area'])
            ->where('status', 'active')
            ->when($frequency !== 'all', fn ($q) => $q->whereHas('program', fn ($pq) => $pq->where('frequency', $frequency)))
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->whereIn('area_id', auth()->user()->officerAreaIds()))
            ->orderByAccountNo()
            ->get();

        return view('collection.savings-list', compact(
            'transactions',
            'frequency',
            'totalCollected',
            'totalNetSavings',
            'totalFund',
            'totalCount',
            'areas',
            'officers',
            'accountOptions'
        ));
    }

    public function savingsDepositForm(Request $request, string $frequency)
    {
        $this->authorize('make deposits');
        $this->assertFrequency($frequency);

        $date = $request->input('date', now()->toDateString());

        return view('collection.savings-deposit', [
            'frequency' => $frequency,
            'date' => $date,
            'officer' => auth()->user(),
            'accountOptions' => $this->savingsAccountOptions($frequency, $request->input('area_id') ? (int) $request->input('area_id') : null),
            'selectedAccount' => $request->filled('account_id') ? SavingsAccount::find($request->input('account_id')) : null,
        ]);
    }

    public function savingsStore(Request $request, string $frequency)
    {
        $this->authorize('make deposits');
        if ($frequency !== 'all') {
            $this->assertFrequency($frequency);
        }

        $data = $request->validate([
            'account_id' => 'required|exists:savings_accounts,id',
            'amount' => 'required|numeric|gt:0',
            'txn_date' => 'required|date',
            'payment_method' => 'nullable|in:cash,bank,bkash,nagad,other',
            'notes' => 'nullable|string|max:255',
            'field_officer_id' => 'nullable|exists:users,id',
        ]);

        $account = SavingsAccount::findOrFail($data['account_id']);
        $officer = auth()->user();

        // Concurrency Guard 1: Atomic cache lock per account and user (5 seconds)
        $lockKey = "savings_collection_lock_{$account->id}_" . (auth()->id() ?? 'guest');
        $lock = Cache::lock($lockKey, 5);

        if (! $lock->get()) {
            return redirect()->back()->with('warning', __('A deposit for this account is already being processed. Please do not click repeatedly.'));
        }

        // Concurrency Guard 2: Recent duplicate check within last 4 seconds
        $recentDuplicate = SavingsTransaction::where('savings_account_id', $account->id)
            ->where('amount', $data['amount'])
            ->where(function ($q) use ($data) {
                $q->where('gross_amount', $data['amount'])
                    ->orWhere('amount', $data['amount']);
            })
            ->where('txn_date', $data['txn_date'])
            ->where('created_at', '>=', now()->subSeconds(4))
            ->first();

        if ($recentDuplicate) {
            $lock->release();
            return redirect()->back()->with('warning', __('Deposit of :amount for account :account was already recorded just now. Duplicate submission prevented.', [
                'amount' => '৳' . number_format($data['amount'], 2),
                'account' => $account->account_no,
            ]));
        }

        $officerId = ($request->filled('field_officer_id') && auth()->user()->hasAnyRole(['admin', 'super_admin', 'manager']))
            ? (int) $request->input('field_officer_id')
            : ($account->field_officer_id ?? auth()->id());

        $payload = [
            'amount' => $data['amount'],
            'txn_date' => $data['txn_date'],
            'collection_date' => $data['txn_date'],
            'payment_method' => $data['payment_method'] ?? 'cash',
            'notes' => $data['notes'] ?? null,
            'field_officer_id' => $officerId,
        ];

        try {
            $txn = app(SavingsTransactionService::class)->deposit($account, $payload);
        } catch (\RuntimeException $e) {
            return back()->with('error', __($e->getMessage()));
        } finally {
            $lock->release();
        }

        AuditLog::record('savings_collection.created', $txn, [], $txn->toArray());

        $redirect = $request->filled('redirect_to') ? redirect($request->input('redirect_to')) : redirect()->back();
        return $redirect->with('success', __('Installment collected for :account. Receipt: :txn', ['account' => $account->account_no, 'txn' => $txn->txn_no]));
    }

    public function savingsTransactionUpdate(Request $request, SavingsTransaction $transaction)
    {
        $this->authorize('reverse transactions');

        if (! in_array($transaction->type, ['deposit', 'account_opening'])) {
            return back()->with('error', __('Only savings collection transactions can be edited here.'));
        }

        $data = $request->validate([
            'amount' => 'required|numeric|gt:0',
            'fund_amount' => 'nullable|numeric|min:0',
            'txn_date' => 'required|date',
            'notes' => 'nullable|string|max:255',
            'field_officer_id' => 'nullable|exists:users,id',
        ]);

        $before = $transaction->only(['amount', 'gross_amount', 'fund_amount', 'txn_date', 'notes', 'field_officer_id']);

        try {
            app(SavingsTransactionService::class)->update($transaction, $data);
        } catch (\RuntimeException $e) {
            return back()->with('error', __($e->getMessage()));
        }

        AuditLog::record('savings_transaction.edited', $transaction, $before, $transaction->fresh()->only(['amount', 'gross_amount', 'fund_amount', 'txn_date', 'notes', 'field_officer_id']));

        return back()->with('success', __('Savings collection :no updated.', ['no' => $transaction->txn_no]));
    }

    public function savingsTransactionDestroy(SavingsTransaction $transaction)
    {
        $this->authorize('reverse transactions');

        if (! in_array($transaction->type, ['deposit', 'account_opening'])) {
            return back()->with('error', __('Only savings collection transactions can be deleted here.'));
        }

        try {
            app(SavingsTransactionService::class)->delete($transaction);
        } catch (\RuntimeException $e) {
            return back()->with('error', __($e->getMessage()));
        }

        AuditLog::record('savings_transaction.deleted', $transaction, $transaction->toArray(), []);

        return back()->with('success', __('Savings collection :no deleted. The account balance and cash entry were restored.', ['no' => $transaction->txn_no]));
    }

    public function savingsDetails(Request $request, string $frequency)
    {
        $this->authorize('make deposits');
        $this->assertFrequency($frequency);

        $data = $request->validate([
            'account_id' => 'required|exists:savings_accounts,id',
            'date' => 'nullable|date',
        ]);

        $date = $data['date'] ?? now()->toDateString();
        $parsedDate = Carbon::parse($date);
        $month = $parsedDate->month;
        $year = $parsedDate->year;

        $account = SavingsAccount::with([
            'member',
            'program',
            'area',
            'transactions' => fn ($q) => $q->where('status', 'posted')
                ->where(function ($sq) use ($frequency, $date, $month, $year) {
                    if ($frequency === 'monthly') {
                        $sq->where(fn ($ssq) => $ssq->whereYear('txn_date', $year)->whereMonth('txn_date', $month))
                           ->orWhereDate('txn_date', '<=', $date);
                    } else {
                        $sq->whereDate('txn_date', '<=', $date);
                    }
                }),
        ])
            ->where('status', 'active')
            ->whereHas('program', fn ($q) => $q->where('frequency', $frequency))
            ->findOrFail($data['account_id']);

        $this->authorize('view', $account);

        $row = $this->sheetService->buildSavingsRow($account, $date);

        return view('collection._savings-account-details', compact('row', 'date'));
    }

    public function loanDetails(Request $request, string $frequency)
    {
        $this->authorize('collect repayments');
        $this->assertFrequency($frequency);

        $data = $request->validate([
            'loan_id' => 'required|exists:loans,id',
            'date' => 'nullable|date',
        ]);

        $date = $data['date'] ?? now()->toDateString();

        $loan = Loan::with(['member', 'product', 'area', 'schedules', 'transactions' => fn ($q) => $q->where('type', 'repayment')->where('status', 'posted')->whereDate('txn_date', '<=', $date)])
            ->where('frequency', $frequency)
            ->findOrFail($data['loan_id']);

        $this->authorize('view', $loan);

        $row = $this->sheetService->buildLoanRow($loan, $date, $frequency);

        return view('collection._loans-details', compact('row', 'date'));
    }

    public function savingsPrint(Request $request, string $frequency)
    {
        $this->authorize('make deposits');
        $this->assertFrequency($frequency);

        $date = $request->input('date', now()->toDateString());
        $officer = auth()->user();

        $accounts = $this->savingsQuery($request, $frequency, $date)->get();

        $rows = $accounts->map(fn ($account) => $this->sheetService->buildSavingsRow($account, $date));

        $transactions = $this->savingsTransactions($request, $frequency, $date);

        $totals = [
            'expected' => $rows->sum('expected'),
            'collected' => $rows->sum('collected'),
            'fund' => (float) $transactions->sum('fund_amount'),
            'month_fund' => $rows->sum('fund'),
            'net_savings' => $rows->sum('net_savings'),
            'due' => $rows->sum('due'),
            'overdue' => 0,
        ];

        return view('collection.savings_print', compact('rows', 'totals', 'date', 'frequency'));
    }

    public function loanSheet(Request $request, string $frequency)
    {
        $this->authorize('collect repayments');
        $this->assertFrequency($frequency);

        $date = $request->input('date', now()->toDateString());
        $officer = auth()->user();

        $loans = $this->loanQuery($request, $frequency, $date)->get();

        $rows = $loans->map(fn ($loan) => $this->sheetService->buildLoanRow($loan, $date, $frequency));

        $transactions = $this->loanTransactions($request, $frequency, $date);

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

        $view = auth()->user()->isFieldOfficer() ? 'collection.officer.loans' : 'collection.loans';

        return view($view, [
            'rows' => $rows,
            'totals' => $totals,
            'date' => $date,
            'frequency' => $frequency,
            'areas' => auth()->user()->isFieldOfficer()
                ? Area::whereIn('id', auth()->user()->officerAreaIds())->orderBy('name')->get()
                : Area::orderBy('name')->get(),
            'officer' => auth()->user(),
            'loanOptions' => $this->loanOptions($frequency, $date, $request->input('area_id') ? (int) $request->input('area_id') : null),
            'selectedLoan' => $request->filled('loan_id') ? Loan::find($request->input('loan_id')) : null,
            'transactions' => $this->loanTransactions($request, $frequency, $date),
        ]);
    }

    public function loansList(Request $request)
    {
        $this->authorize('collect repayments');

        $frequency = $request->input('frequency', $request->input('tab', 'daily'));
        if (! in_array($frequency, ['daily', 'weekly', 'monthly', 'all'], true)) {
            $frequency = 'daily';
        }

        $query = LoanTransaction::with(['member', 'loan.product', 'loan.area', 'area', 'fieldOfficer', 'receiver', 'fundTransaction'])
            ->where('type', 'repayment')
            ->where('status', 'posted');

        if ($frequency !== 'all') {
            $query->whereHas('loan', fn ($q) => $q->where('frequency', $frequency));
        }

        if (auth()->user()->isFieldOfficer()) {
            $query->where(function ($q) {
                $q->where('field_officer_id', auth()->id())
                    ->orWhere('received_by', auth()->id());
            });
        }

        if ($request->filled('member')) {
            $term = trim($request->input('member'));
            $query->where(function ($w) use ($term) {
                $w->whereHas('member', fn ($q) => $q->where('name', 'like', "%{$term}%")->orWhere('mobile', 'like', "%{$term}%"))
                    ->orWhereHas('loan', fn ($q) => $q->whereAccountNo($term));
            });
        }

        if ($request->filled('loan_no')) {
            $loanNo = trim($request->input('loan_no'));
            $query->whereHas('loan', fn ($q) => $q->whereAccountNo($loanNo));
        }

        if ($request->filled('field_officer_id')) {
            $query->where('field_officer_id', $request->input('field_officer_id'));
        }

        if ($request->filled('area_id')) {
            $areaId = $request->input('area_id');
            $query->where(function ($q) use ($areaId) {
                $q->where('area_id', $areaId)
                    ->orWhereHas('loan', fn ($sq) => $sq->where('area_id', $areaId));
            });
        }

        if ($request->filled('date_from')) {
            $query->whereDate('txn_date', '>=', $request->input('date_from'));
        }
        if ($request->filled('date_to')) {
            $query->whereDate('txn_date', '<=', $request->input('date_to'));
        }

        $summaryQuery = clone $query;
        $totalCollected = (float) $summaryQuery->sum(DB::raw('COALESCE(gross_amount, amount + fund_amount)'));
        $totalPrincipal = (float) $summaryQuery->sum('principal_paid');
        $totalInterest = (float) $summaryQuery->sum('interest_paid');
        $totalFund = (float) $summaryQuery->sum('fund_amount');
        $totalCount = $summaryQuery->count();

        $transactions = $query->orderByDesc('txn_date')->orderByDesc('id')->paginate(20)->withQueryString();

        $areas = auth()->user()->isFieldOfficer()
            ? Area::whereIn('id', auth()->user()->officerAreaIds())->orderBy('name')->get()
            : Area::orderBy('name')->get();

        $officers = User::whereHas('roles', fn ($q) => $q->whereIn('name', ['field_officer', 'admin', 'super_admin', 'manager']))->inMyAreas()->orderBy('name')->get();

        $loanOptions = Loan::with(['member', 'product', 'area'])
            ->whereIn('status', ['disbursed', 'active', 'overdue'])
            ->when($frequency !== 'all', fn ($q) => $q->where('frequency', $frequency))
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->whereIn('area_id', auth()->user()->officerAreaIds()))
            ->orderByAccountNo()
            ->get();

        return view('collection.loans-list', compact(
            'transactions',
            'frequency',
            'totalCollected',
            'totalPrincipal',
            'totalInterest',
            'totalFund',
            'totalCount',
            'areas',
            'officers',
            'loanOptions'
        ));
    }

    public function loanRepayForm(Request $request, string $frequency)
    {
        $this->authorize('collect repayments');
        $this->assertFrequency($frequency);

        $date = $request->input('date', now()->toDateString());

        return view('collection.loans-repay', [
            'frequency' => $frequency,
            'date' => $date,
            'officer' => auth()->user(),
            'loanOptions' => $this->loanOptions($frequency, $date, $request->input('area_id') ? (int) $request->input('area_id') : null),
            'selectedLoan' => $request->filled('loan_id') ? Loan::find($request->input('loan_id')) : null,
        ]);
    }

    public function loanStore(Request $request, string $frequency)
    {
        $this->authorize('collect repayments');
        if ($frequency !== 'all') {
            $this->assertFrequency($frequency);
        }

        if (! $request->filled('collection_date') && $request->filled('txn_date')) {
            $request->merge(['collection_date' => $request->input('txn_date')]);
        }

        $data = $request->validate([
            'loan_id' => 'required|exists:loans,id',
            'amount' => 'required|numeric|gt:0',
            'fund_amount' => 'nullable|numeric|min:0',
            'collection_date' => 'required|date',
            'payment_method' => 'nullable|in:cash,bank,bkash,nagad,other',
            'notes' => 'nullable|string|max:255',
            'field_officer_id' => 'nullable|exists:users,id',
        ]);

        $loan = Loan::findOrFail($data['loan_id']);
        $officer = auth()->user();

        // Concurrency Guard 1: Atomic cache lock per loan and user (5 seconds)
        $lockKey = "loan_collection_lock_{$loan->id}_" . (auth()->id() ?? 'guest');
        $lock = Cache::lock($lockKey, 5);

        if (! $lock->get()) {
            return redirect()->back()->with('warning', __('A repayment for this loan is already being processed. Please do not click repeatedly.'));
        }

        // Concurrency Guard 2: Recent duplicate check within last 4 seconds
        $recentDuplicate = LoanTransaction::where('loan_id', $loan->id)
            ->where('type', 'repayment')
            ->where('amount', $data['amount'])
            ->where('collection_date', $data['collection_date'])
            ->where('created_at', '>=', now()->subSeconds(4))
            ->first();

        if ($recentDuplicate) {
            $lock->release();
            return redirect()->back()->with('warning', __('Repayment of :amount for loan :loan was already recorded just now. Duplicate submission prevented.', [
                'amount' => '৳' . number_format($data['amount'], 2),
                'loan' => $loan->account_no,
            ]));
        }

        $effectiveFreq = ($frequency === 'all') ? $loan->frequency : $frequency;
        $fundAmount = 0.0;
        if ($effectiveFreq === 'monthly') {
            $fundAmount = $request->has('fund_amount') && $request->input('fund_amount') !== null && $request->input('fund_amount') !== ''
                ? (float) $request->input('fund_amount')
                : 100.00;
        } elseif ($request->filled('fund_amount')) {
            $fundAmount = (float) $request->input('fund_amount');
        }

        $officerId = ($request->filled('field_officer_id') && auth()->user()->hasAnyRole(['admin', 'super_admin', 'manager']))
            ? (int) $request->input('field_officer_id')
            : ($loan->field_officer_id ?? auth()->id());

        $payload = [
            'amount' => $data['amount'],
            'fund_amount' => $fundAmount,
            'collection_date' => $data['collection_date'],
            'payment_method' => $data['payment_method'] ?? 'cash',
            'notes' => $data['notes'] ?? null,
            'field_officer_id' => $officerId,
        ];

        try {
            $txn = app(LoanRepaymentService::class)->collect($loan, $payload);
        } catch (\RuntimeException $e) {
            return back()->with('error', __($e->getMessage()));
        } finally {
            $lock->release();
        }

        AuditLog::record('loan_collection.created', $txn, [], $txn->toArray());

        $redirect = $request->filled('redirect_to') ? redirect($request->input('redirect_to')) : redirect()->back();
        return $redirect->with('success', __('Installment collected for :loan. Receipt: :txn', ['loan' => $loan->account_no, 'txn' => $txn->txn_no]));
    }

    public function loanTransactionUpdate(Request $request, LoanTransaction $transaction)
    {
        $this->authorize('reverse transactions');

        if ($transaction->type !== 'repayment') {
            return back()->with('error', __('Only loan repayment transactions can be edited here.'));
        }

        $data = $request->validate([
            'amount' => 'required|numeric|gt:0',
            'fund_amount' => 'nullable|numeric|min:0',
            'collection_date' => 'required|date',
            'notes' => 'nullable|string|max:255',
            'field_officer_id' => 'nullable|exists:users,id',
        ]);

        $before = $transaction->only(['amount', 'gross_amount', 'fund_amount', 'collection_date', 'notes', 'field_officer_id']);

        try {
            $txn = app(LoanRepaymentService::class)->update($transaction, $data);
        } catch (\RuntimeException $e) {
            return back()->with('error', __($e->getMessage()));
        }

        AuditLog::record('loan_repayment.edited', $txn, $before, $txn->fresh()->only(['amount', 'gross_amount', 'fund_amount', 'collection_date', 'notes', 'field_officer_id']));

        return back()->with('success', __('Loan repayment :no updated.', ['no' => $txn->txn_no]));
    }

    public function loanTransactionDestroy(LoanTransaction $transaction)
    {
        $this->authorize('reverse transactions');

        if ($transaction->type !== 'repayment') {
            return back()->with('error', __('Only loan repayment transactions can be deleted here.'));
        }

        try {
            app(LoanRepaymentService::class)->delete($transaction);
        } catch (\RuntimeException $e) {
            return back()->with('error', __($e->getMessage()));
        }

        AuditLog::record('loan_repayment.deleted', $transaction, $transaction->toArray(), []);

        return back()->with('success', __('Loan repayment :no deleted. Loan balances and cash entries were restored.', ['no' => $transaction->txn_no]));
    }

    public function loanPrint(Request $request, string $frequency)
    {
        $this->authorize('collect repayments');
        $this->assertFrequency($frequency);

        $date = $request->input('date', now()->toDateString());
        $officer = auth()->user();

        $loans = $this->loanQuery($request, $frequency, $date)->get();

        $rows = $loans->map(fn ($loan) => $this->sheetService->buildLoanRow($loan, $date, $frequency));

        $transactions = $this->loanTransactions($request, $frequency, $date);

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

        return view('collection.loans_print', compact('rows', 'totals', 'date', 'frequency'));
    }


    protected function savingsQuery(Request $request, string $frequency, string $date): \Illuminate\Database\Eloquent\Builder
    {
        return $this->sheetService->savingsQuery(
            auth()->user(),
            $frequency,
            $date,
            $request->filled('area_id') ? (int) $request->input('area_id') : null,
            $request->filled('account_id') ? (int) $request->input('account_id') : null
        );
    }

    protected function savingsAccountOptions(string $frequency, ?int $areaId = null): \Illuminate\Database\Eloquent\Collection
    {
        $officer = auth()->user();

        $accounts = SavingsAccount::with(['member', 'program', 'area:id,name'])
            ->where('status', 'active')
            ->whereHas('program', fn ($q) => $q->where('frequency', $frequency))
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->whereIn('area_id', auth()->user()->officerAreaIds()))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->get();

        return $this->sortByAreaAndNumber($accounts);
    }

    protected function loanQuery(Request $request, string $frequency, string $date): \Illuminate\Database\Eloquent\Builder
    {
        return $this->sheetService->loanQuery(
            auth()->user(),
            $frequency,
            $date,
            $request->filled('area_id') ? (int) $request->input('area_id') : null,
            $request->filled('loan_id') ? (int) $request->input('loan_id') : null
        );
    }

    protected function loanOptions(string $frequency, string $date, ?int $areaId = null): \Illuminate\Database\Eloquent\Collection
    {
        $officer = auth()->user();

        $loans = Loan::with(['member', 'product', 'area:id,name'])
            ->whereIn('status', ['disbursed', 'active', 'overdue'])
            ->where('frequency', $frequency)
            ->whereHas('schedules', function ($q) {
                $q->whereIn('status', ['due', 'partial', 'overdue']);
            })
            ->when(auth()->user()->isFieldOfficer(), fn ($q) => $q->whereIn('area_id', auth()->user()->officerAreaIds()))
            ->when($areaId, fn ($q) => $q->where('area_id', $areaId))
            ->get();

        return $this->sortByAreaAndNumber($loans);
    }

    /**
     * Account numbers repeat per area, so dropdowns list products grouped by area
     * (see the views' optgroups) and by account number inside each area.
     */
    private function sortByAreaAndNumber(\Illuminate\Database\Eloquent\Collection $items): \Illuminate\Database\Eloquent\Collection
    {
        return $items->sortBy([
            fn ($a, $b) => strcmp((string) $a->area?->name, (string) $b->area?->name),
            fn ($a, $b) => ($a->account?->account_no ?? PHP_INT_MAX) <=> ($b->account?->account_no ?? PHP_INT_MAX),
        ])->values();
    }

    protected function savingsTransactions(Request $request, string $frequency, string $date): \Illuminate\Database\Eloquent\Collection
    {
        return $this->sheetService->savingsTransactions(
            auth()->user(),
            $frequency,
            $date,
            $request->filled('area_id') ? (int) $request->input('area_id') : null,
            $request->filled('account_id') ? (int) $request->input('account_id') : null
        );
    }

    protected function loanTransactions(Request $request, string $frequency, string $date): \Illuminate\Database\Eloquent\Collection
    {
        return $this->sheetService->loanTransactions(
            auth()->user(),
            $frequency,
            $date,
            $request->filled('area_id') ? (int) $request->input('area_id') : null,
            $request->filled('loan_id') ? (int) $request->input('loan_id') : null
        );
    }

    protected function assertFrequency(string $frequency): void
    {
        abort_unless(in_array($frequency, self::FREQUENCIES, true), 404);
    }
}