<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CashRegister;
use App\Models\Loan;
use App\Models\Member;
use App\Models\SavingsAccount;
use App\Models\SavingsTransaction;
use App\Models\LoanTransaction;
use App\Models\FieldOfficerSettlement;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        Loan::refreshOverdueStatus();

        $officer = $request->user();
        $isFieldOfficer = $officer->isFieldOfficer() && ! $officer->hasAnyRole(['super_admin', 'admin', 'manager']);
        $today = now()->toDateString();
        $startOfMonth = now()->startOfMonth()->toDateString();
        $endOfMonth = now()->endOfMonth()->toDateString();
        $areaIds = $officer->officerAreaIds();

        // Scope helper for field officer & areas
        $scopeTxn = function ($query) use ($isFieldOfficer, $officer, $areaIds) {
            if ($isFieldOfficer) {
                $query->where(function ($q) use ($officer, $areaIds) {
                    $q->where('field_officer_id', $officer->id)
                      ->orWhere('received_by', $officer->id)
                      ->orWhereIn('area_id', $areaIds);
                });
            }
            return $query;
        };

        // --- TODAY KPIs ---
        // 1. Today Loan Given (Disbursed)
        $todayLoanDisbursedQuery = LoanTransaction::where('type', 'disbursement')
            ->where('status', 'posted')
            ->whereDate('txn_date', $today);
        $todayLoanGiven = (float) $scopeTxn($todayLoanDisbursedQuery)->sum('amount');
        
        $todayLoanFromLoansQuery = Loan::where('status', '!=', 'cancelled')->whereDate('disbursement_date', $today);
        if ($isFieldOfficer) {
            $todayLoanFromLoansQuery->where(fn ($q) => $q->where('field_officer_id', $officer->id)->orWhereIn('area_id', $areaIds));
        }
        $todayLoanGiven = max($todayLoanGiven, (float) $todayLoanFromLoansQuery->sum('principal_amount'));

        // 2. Today Loan Collection (Repayments)
        $todayLoanRepayQuery = LoanTransaction::where('type', 'repayment')
            ->where('status', 'posted')
            ->whereDate('txn_date', $today);
        $todayLoanCollection = (float) $scopeTxn($todayLoanRepayQuery)->sum('amount');

        // 3. Today Savings Collection (Deposit + Opening balance)
        $todaySavingsDepQuery = SavingsTransaction::where('status', 'posted')
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereDate('txn_date', $today);
        $todaySavingsCollection = (float) $scopeTxn($todaySavingsDepQuery)->sum('amount');

        // 4. Today Savings Withdraw
        $todaySavingsWithdrawQuery = SavingsTransaction::where('status', 'posted')
            ->where('type', 'withdrawal')
            ->whereDate('txn_date', $today);
        $todaySavingsWithdraw = (float) $scopeTxn($todaySavingsWithdrawQuery)->sum('amount');

        // --- THIS MONTH KPIs (MTD) ---
        // 5. This Month Loan Given
        $monthLoanDisbursedQuery = LoanTransaction::where('type', 'disbursement')
            ->where('status', 'posted')
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $monthLoanGiven = (float) $scopeTxn($monthLoanDisbursedQuery)->sum('amount');

        $monthLoanFromLoansQuery = Loan::where('status', '!=', 'cancelled')->whereBetween('disbursement_date', [$startOfMonth, $endOfMonth]);
        if ($isFieldOfficer) {
            $monthLoanFromLoansQuery->where(fn ($q) => $q->where('field_officer_id', $officer->id)->orWhereIn('area_id', $areaIds));
        }
        $monthLoanGiven = max($monthLoanGiven, (float) $monthLoanFromLoansQuery->sum('principal_amount'));

        // 6. This Month Loan Collection
        $monthLoanRepayQuery = LoanTransaction::where('type', 'repayment')
            ->where('status', 'posted')
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $monthLoanCollection = (float) $scopeTxn($monthLoanRepayQuery)->sum('amount');

        // 7. This Month Savings Collection
        $monthSavingsDepQuery = SavingsTransaction::where('status', 'posted')
            ->whereIn('type', ['deposit', 'account_opening'])
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $monthSavingsCollection = (float) $scopeTxn($monthSavingsDepQuery)->sum('amount');

        // 8. This Month Savings Withdraw
        $monthSavingsWithdrawQuery = SavingsTransaction::where('status', 'posted')
            ->where('type', 'withdrawal')
            ->whereBetween('txn_date', [$startOfMonth, $endOfMonth]);
        $monthSavingsWithdraw = (float) $scopeTxn($monthSavingsWithdrawQuery)->sum('amount');

        // 9. This Month Net Savings Growth
        $monthNetSavings = $monthSavingsCollection - $monthSavingsWithdraw;

        // --- PORTFOLIO & OVERALL ---
        $expectedQuery = SavingsAccount::where('status', 'active');
        $overdueQuery = Loan::where('status', 'overdue');
        $membersQuery = Member::query();
        $activeMembersQuery = Member::where('status', 'active');
        $activeSavingsQuery = SavingsAccount::where('status', 'active');
        $activeLoansQuery = Loan::whereIn('status', ['disbursed', 'active', 'overdue']);

        if ($isFieldOfficer) {
            $expectedQuery->whereIn('area_id', $areaIds);
            $overdueQuery->whereIn('area_id', $areaIds);
            $membersQuery->whereIn('area_id', $areaIds);
            $activeMembersQuery->whereIn('area_id', $areaIds);
            $activeSavingsQuery->whereIn('area_id', $areaIds);
            $activeLoansQuery->whereIn('area_id', $areaIds);
        }

        $expectedToday = (float) $expectedQuery->sum('expected_deposit');
        $overdueLoans = $overdueQuery->count();
        $totalSavingsBalance = (float) $activeSavingsQuery->sum('current_balance');
        $totalLoanOutstanding = (float) $activeLoansQuery->sum('outstanding');
        $activeLoansCount = $activeLoansQuery->count();

        $pendingSettlement = FieldOfficerSettlement::where('field_officer_id', $officer->id)
            ->whereIn('status', ['pending', 'submitted'])->latest()->first();

        $collectedTotal = (float) SavingsTransaction::where('field_officer_id', $officer->id)
            ->where('status', 'posted')->whereIn('type', ['deposit', 'account_opening'])->sum('amount')
            + (float) LoanTransaction::where('field_officer_id', $officer->id)
            ->where('type', 'repayment')->where('status', 'posted')->sum('amount');

        $submitted = (float) FieldOfficerSettlement::where('field_officer_id', $officer->id)
            ->where('status', 'received')->sum('cash_submitted');

        return response()->json([
            'assigned_members' => $membersQuery->count(),
            'active_members' => $activeMembersQuery->count(),
            'active_savings_accounts' => $activeSavingsQuery->count(),
            'total_savings_balance' => $totalSavingsBalance,
            'active_loans_count' => $activeLoansCount,
            'total_loan_outstanding' => $totalLoanOutstanding,
            'expected_today' => $expectedToday,

            // Today KPIs
            'today_loan_given' => $todayLoanGiven,
            'today_loan_collection' => $todayLoanCollection,
            'today_savings_collection' => $todaySavingsCollection,
            'today_savings_withdraw' => $todaySavingsWithdraw,
            'today_collection' => $todaySavingsCollection + $todayLoanCollection,

            // This Month KPIs (MTD)
            'month_loan_given' => $monthLoanGiven,
            'month_loan_collection' => $monthLoanCollection,
            'month_savings_collection' => $monthSavingsCollection,
            'month_savings_withdraw' => $monthSavingsWithdraw,
            'month_net_savings' => $monthNetSavings,

            'overdue_loans' => $overdueLoans,
            'pending_settlement' => $pendingSettlement ? [
                'id' => $pendingSettlement->id,
                'settlement_no' => $pendingSettlement->settlement_no,
                'status' => $pendingSettlement->status,
            ] : null,
            'cash_in_hand' => max(0, $collectedTotal - $submitted),
            'week_labels' => $this->weekLabels(),
            'week_savings' => $this->dailyCollection('savings', 7, $isFieldOfficer ? $officer->id : null),
            'week_loans' => $this->dailyCollection('loans', 7, $isFieldOfficer ? $officer->id : null),
        ]);
    }

    protected function weekLabels(int $days = 7): array
    {
        return collect(range($days - 1, 0))->map(fn ($i) => now()->subDays($i)->format('d M'))->toArray();
    }

    protected function dailyCollection(string $module, int $days = 7, ?int $officerId = null): array
    {
        $start = now()->subDays($days - 1)->startOfDay();

        $query = $module === 'savings'
            ? SavingsTransaction::whereDate('txn_date', '>=', $start)
                ->where('type', 'deposit')->where('status', 'posted')
            : LoanTransaction::whereDate('txn_date', '>=', $start)
                ->where('type', 'repayment')->where('status', 'posted');

        if ($officerId) {
            $query->where(fn ($q) => $q->where('field_officer_id', $officerId)->orWhere('received_by', $officerId));
        }

        $rows = $query->selectRaw('DATE(txn_date) as d, SUM(amount) as total')
            ->groupBy('d')->pluck('total', 'd');

        return collect(range($days - 1, 0))->map(fn ($i) => (float) $rows->get(now()->subDays($i)->toDateString(), 0))->values()->toArray();
    }
}
