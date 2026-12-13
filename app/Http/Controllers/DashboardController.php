<?php

namespace App\Http\Controllers;

use App\Models\CashRegister;
use App\Models\Loan;
use App\Models\Member;
use App\Models\SavingsAccount;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index()
    {
        Loan::refreshOverdueStatus();

        $user = auth()->user();

        if ($user->isFieldOfficer()) {
            return $this->officerDashboard($user);
        }

        return $this->adminDashboard($user);
    }

    protected function adminDashboard($user): \Illuminate\View\View
    {
        $today = now()->toDateString();
        $startOfMonth = now()->startOfMonth()->toDateString();
        $endOfMonth = now()->endOfMonth()->toDateString();

        $todaySavingsCollection = (float) \App\Models\SavingsTransaction::whereDate('txn_date', $today)
            ->whereIn('type', ['deposit', 'account_opening'])->where('status', 'posted')->sum('amount');
        $todaySavingsWithdraw = (float) \App\Models\SavingsTransaction::whereDate('txn_date', $today)
            ->where('type', 'withdrawal')->where('status', 'posted')->sum('amount');

        $todayLoanCollection = (float) \App\Models\LoanTransaction::whereDate('txn_date', $today)
            ->where('type', 'repayment')->where('status', 'posted')->sum('amount');
        $todayDisbursement = (float) \App\Models\LoanTransaction::whereDate('txn_date', $today)
            ->where('type', 'disbursement')->where('status', 'posted')->sum('amount');

        $monthLoanGiven = (float) \App\Models\LoanTransaction::whereBetween('txn_date', [$startOfMonth, $endOfMonth])
            ->where('type', 'disbursement')->where('status', 'posted')->sum('amount');
        $monthLoanCollection = (float) \App\Models\LoanTransaction::whereBetween('txn_date', [$startOfMonth, $endOfMonth])
            ->where('type', 'repayment')->where('status', 'posted')->sum('amount');
        $monthSavingsCollection = (float) \App\Models\SavingsTransaction::whereBetween('txn_date', [$startOfMonth, $endOfMonth])
            ->whereIn('type', ['deposit', 'account_opening'])->where('status', 'posted')->sum('amount');
        $monthSavingsWithdraw = (float) \App\Models\SavingsTransaction::whereBetween('txn_date', [$startOfMonth, $endOfMonth])
            ->where('type', 'withdrawal')->where('status', 'posted')->sum('amount');

        $monthExpense = (float) \App\Models\Expense::whereBetween('expense_date', [$startOfMonth, $endOfMonth])
            ->where('status', 'posted')->sum('amount');
        $todayExpense = (float) \App\Models\Expense::whereDate('expense_date', $today)
            ->where('status', 'posted')->sum('amount');

        $totalMembers = Member::count();
        $activeMembers = Member::where('status', 'active')->count();
        $newMembersMonth = Member::whereBetween('membership_date', [$startOfMonth, $endOfMonth])->count();
        $inactiveMembers = Member::whereIn('status', ['inactive', 'suspended', 'closed'])->count();

        $totalSavings = (float) SavingsAccount::where('status', 'active')->sum('current_balance');
        $activeSavingsCount = SavingsAccount::where('status', 'active')->count();
        $closedSavingsCount = SavingsAccount::where('status', 'closed')->count();

        $totalOutstanding = (float) Loan::whereIn('status', ['disbursed', 'active', 'overdue'])->sum('outstanding');
        $activeLoansCount = Loan::whereIn('status', ['disbursed', 'active'])->count();
        $paidLoansCount = Loan::where('status', 'paid')->count();
        $totalOverdue = Loan::where('status', 'overdue')->count();
        $overdueOutstanding = (float) Loan::where('status', 'overdue')->sum('outstanding');
        $overdueInstallmentsAmount = (float) \App\Models\LoanSchedule::where('status', 'overdue')->sum(DB::raw('total - paid'));

        $totalPayableAllTime = (float) Loan::sum('total_payable');
        $totalPaidAllTime = (float) Loan::sum('total_paid');
        $recoveryRate = $totalPayableAllTime > 0 ? min(100, round(($totalPaidAllTime / $totalPayableAllTime) * 100, 1)) : 0;
        $parRatio = $totalOutstanding > 0 ? min(100, round(($overdueOutstanding / $totalOutstanding) * 100, 1)) : 0;
        $savingsToLoanRatio = $totalOutstanding > 0 ? round(($totalSavings / $totalOutstanding) * 100, 1) : 0;

        $todayTotalInflow = $todaySavingsCollection + $todayLoanCollection;
        $todayTotalOutflow = $todayDisbursement + $todaySavingsWithdraw + $todayExpense;
        $todayNetSurplus = $todayTotalInflow - $todayTotalOutflow;

        $monthTotalInflow = $monthSavingsCollection + $monthLoanCollection;
        $monthTotalOutflow = $monthLoanGiven + $monthSavingsWithdraw + $monthExpense;
        $monthNetSurplus = $monthTotalInflow - $monthTotalOutflow;

        $data = [
            'totalMembers' => $totalMembers,
            'activeMembers' => $activeMembers,
            'newMembersMonth' => $newMembersMonth,
            'inactiveMembers' => $inactiveMembers,

            'totalSavings' => $totalSavings,
            'activeSavingsCount' => $activeSavingsCount,
            'closedSavingsCount' => $closedSavingsCount,
            'todaySavingsCollection' => $todaySavingsCollection,
            'todaySavingsWithdraw' => $todaySavingsWithdraw,

            'totalOutstanding' => $totalOutstanding,
            'activeLoans' => $activeLoansCount,
            'paidLoans' => $paidLoansCount,
            'totalOverdue' => $totalOverdue,
            'overdueOutstanding' => $overdueOutstanding,
            'overdueInstallmentsAmount' => $overdueInstallmentsAmount,

            'recoveryRate' => $recoveryRate,
            'parRatio' => $parRatio,
            'savingsToLoanRatio' => $savingsToLoanRatio,

            'todayLoanCollection' => $todayLoanCollection,
            'todayDisbursement' => $todayDisbursement,
            'todayExpense' => $todayExpense,
            'todayCollection' => $todayTotalInflow,
            'todayTotalOutflow' => $todayTotalOutflow,
            'todayNetSurplus' => $todayNetSurplus,

            // Month KPIs
            'monthLoanGiven' => $monthLoanGiven,
            'monthLoanCollection' => $monthLoanCollection,
            'monthSavingsCollection' => $monthSavingsCollection,
            'monthSavingsWithdraw' => $monthSavingsWithdraw,
            'monthNetSavings' => $monthSavingsCollection - $monthSavingsWithdraw,
            'monthExpense' => $monthExpense,
            'monthTotalInflow' => $monthTotalInflow,
            'monthTotalOutflow' => $monthTotalOutflow,
            'monthNetSurplus' => $monthNetSurplus,

            'cashBalance' => $this->currentCashBalance(),
            'weekLabels' => $this->weekLabels(),
            'weekSavings' => $this->dailyCollection('savings', 7),
            'weekLoans' => $this->dailyCollection('loans', 7),
            'portfolio' => [
                'savings' => $totalSavings,
                'loans' => $totalOutstanding,
            ],
        ];

        $data['recentTransactions'] = $this->recentTransactions(10);

        return view('dashboard', $data);
    }

    protected function officerDashboard($user): \Illuminate\View\View
    {
        $officer = $user;
        $today = now()->toDateString();
        $startOfMonth = now()->startOfMonth()->toDateString();
        $endOfMonth = now()->endOfMonth()->toDateString();
        $areaIds = $officer->officerAreaIds();

        $scope = function ($q) use ($officer, $areaIds) {
            $q->where(fn ($sub) => $sub->where('field_officer_id', $officer->id)->orWhere('received_by', $officer->id)->orWhereIn('area_id', $areaIds));
        };

        $todaySavingsQuery = \App\Models\SavingsTransaction::where('status', 'posted')
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereDate('txn_date', $today);
        $scope($todaySavingsQuery);
        $todaySavingsCollection = (float) $todaySavingsQuery->sum('amount');

        $todaySavingsWithdrawQuery = \App\Models\SavingsTransaction::where('status', 'posted')
            ->where('type', 'withdrawal')
            ->whereDate('txn_date', $today);
        $scope($todaySavingsWithdrawQuery);
        $todaySavingsWithdraw = (float) $todaySavingsWithdrawQuery->sum('amount');

        $todayLoanRepayQuery = \App\Models\LoanTransaction::where('type', 'repayment')->where('status', 'posted')
            ->whereDate('txn_date', $today);
        $scope($todayLoanRepayQuery);
        $todayLoanCollection = (float) $todayLoanRepayQuery->sum('amount');

        $todayDisbursementQuery = \App\Models\LoanTransaction::where('type', 'disbursement')->where('status', 'posted')
            ->whereDate('txn_date', $today);
        $scope($todayDisbursementQuery);
        $todayDisbursement = (float) $todayDisbursementQuery->sum('amount');

        // Month
        $monthLoanGivenQuery = \App\Models\LoanTransaction::where('type', 'disbursement')->where('status', 'posted')
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $scope($monthLoanGivenQuery);
        $monthLoanGiven = (float) $monthLoanGivenQuery->sum('amount');

        $monthLoanRepayQuery = \App\Models\LoanTransaction::where('type', 'repayment')->where('status', 'posted')
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $scope($monthLoanRepayQuery);
        $monthLoanCollection = (float) $monthLoanRepayQuery->sum('amount');

        $monthSavingsDepQuery = \App\Models\SavingsTransaction::where('status', 'posted')
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $scope($monthSavingsDepQuery);
        $monthSavingsCollection = (float) $monthSavingsDepQuery->sum('amount');

        $monthSavingsWithdrawQuery = \App\Models\SavingsTransaction::where('status', 'posted')
            ->where('type', 'withdrawal')
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $scope($monthSavingsWithdrawQuery);
        $monthSavingsWithdraw = (float) $monthSavingsWithdrawQuery->sum('amount');

        $todayTotal = $todaySavingsCollection + $todayLoanCollection;

        $expectedToday = \App\Models\SavingsAccount::where('status', 'active')
            ->whereIn('area_id', $areaIds)->sum('expected_deposit');

        $overdueLoans = Loan::whereIn('area_id', $areaIds)
            ->where('status', 'overdue')->with('member')->get();

        $pendingSettlement = \App\Models\FieldOfficerSettlement::where('field_officer_id', $officer->id)
            ->whereIn('status', ['pending', 'submitted'])->latest()->first();

        $collectedTotal = (float) \App\Models\SavingsTransaction::where('field_officer_id', $officer->id)
            ->where('status', 'posted')->whereIn('type', ['deposit', 'account_opening'])->sum('amount')
            + (float) \App\Models\LoanTransaction::where('field_officer_id', $officer->id)
            ->where('type', 'repayment')->where('status', 'posted')->sum('amount');

        $submitted = (float) \App\Models\FieldOfficerSettlement::where('field_officer_id', $officer->id)
            ->where('status', 'received')->sum('cash_submitted');

        return view('dashboard', [
            'isOfficer' => true,
            'officer' => $officer,
            'assignedMembers' => Member::whereIn('area_id', $areaIds)->count(),
            'activeSavingsAccounts' => SavingsAccount::whereIn('area_id', $areaIds)->where('status', 'active')->count(),
            'totalSavings' => SavingsAccount::whereIn('area_id', $areaIds)->where('status', 'active')->sum('current_balance'),
            'totalOutstanding' => Loan::whereIn('area_id', $areaIds)->whereIn('status', ['disbursed', 'active', 'overdue'])->sum('outstanding'),
            'expectedToday' => $expectedToday,
            'todaySavingsCollection' => $todaySavingsCollection,
            'todaySavingsWithdraw' => $todaySavingsWithdraw,
            'todayLoanCollection' => $todayLoanCollection,
            'todayDisbursement' => $todayDisbursement,
            'todayCollection' => $todayTotal,

            // Month KPIs
            'monthLoanGiven' => $monthLoanGiven,
            'monthLoanCollection' => $monthLoanCollection,
            'monthSavingsCollection' => $monthSavingsCollection,
            'monthSavingsWithdraw' => $monthSavingsWithdraw,
            'monthNetSavings' => $monthSavingsCollection - $monthSavingsWithdraw,

            'overdueLoans' => $overdueLoans,
            'pendingSettlement' => $pendingSettlement,
            'cashInHand' => max(0, $collectedTotal - $submitted),
            'weekLabels' => $this->weekLabels(),
            'weekSavings' => $this->dailyCollection('savings', 7, $officer->id),
            'weekLoans' => $this->dailyCollection('loans', 7, $officer->id),
        ]);
    }

    protected function weekLabels(int $days = 7): array
    {
        return collect(range($days - 1, 0))->map(function ($i) {
            return now()->subDays($i)->translatedFormat('d M');
        })->toArray();
    }

    protected function dailyCollection(string $module, int $days = 7, ?int $officerId = null): array
    {
        $start = now()->subDays($days - 1)->startOfDay();
        $end = now()->endOfDay();

        $query = $module === 'savings'
            ? \App\Models\SavingsTransaction::whereDate('txn_date', '>=', $start)
                ->where('type', 'deposit')->where('status', 'posted')
            : \App\Models\LoanTransaction::whereDate('txn_date', '>=', $start)
                ->where('type', 'repayment')->where('status', 'posted');

        if ($officerId) {
            $query->where(fn ($q) => $q->where('field_officer_id', $officerId)->orWhere('received_by', $officerId));
        }

        $rows = $query->selectRaw('DATE(txn_date) as d, SUM(amount) as total')
            ->groupBy('d')->pluck('total', 'd');

        return collect(range($days - 1, 0))->map(function ($i) use ($rows) {
            return (float) $rows->get(now()->subDays($i)->toDateString(), 0);
        })->values()->toArray();
    }

    protected function currentCashBalance(): float
    {
        $register = CashRegister::where('status', 'open')->latest()->first();

        if ($register) {
            return (float) $register->opening_balance + (float) $register->total_in - (float) $register->total_out;
        }

        $lastClosed = CashRegister::where('status', 'closed')->latest()->first();

        return $lastClosed ? (float) $lastClosed->closing_balance : 0.0;
    }

    protected function recentTransactions(int $limit = 10): \Illuminate\Support\Collection
    {
        $savingsQuery = \App\Models\SavingsTransaction::with(['member', 'account'])
            ->where('status', 'posted');

        if (auth()->check() && auth()->user()->isFieldOfficer()) {
            $savingsQuery->where(fn ($q) => $q->where('field_officer_id', auth()->id())->orWhere('received_by', auth()->id()));
        }

        $savings = $savingsQuery->latest()
            ->limit($limit)
            ->get()
            ->map(function ($txn) {
                $txn->module = 'Savings';
                $txn->txn_ref = $txn->txn_no;
                $txn->txn_type = ucfirst($txn->type);
                $txn->txn_amount = $txn->amount;
                $txn->txn_date_val = $txn->txn_date;
                $txn->related = $txn->member?->name . ' / ' . $txn->account?->account_no;

                return $txn;
            });

        $loansQuery = \App\Models\LoanTransaction::with(['member', 'loan'])
            ->where('status', 'posted');

        if (auth()->check() && auth()->user()->isFieldOfficer()) {
            $loansQuery->where(fn ($q) => $q->where('field_officer_id', auth()->id())->orWhere('received_by', auth()->id()));
        }

        $loans = $loansQuery->latest()
            ->limit($limit)
            ->get()
            ->map(function ($txn) {
                $txn->module = 'Loan';
                $txn->txn_ref = $txn->txn_no;
                $txn->txn_type = ucfirst($txn->type);
                $txn->txn_amount = $txn->amount;
                $txn->txn_date_val = $txn->txn_date;
                $txn->related = $txn->member?->name . ' / ' . $txn->loan?->account_no;

                return $txn;
            });

        return $savings->concat($loans)->sortByDesc('created_at')->take($limit)->values();
    }
}