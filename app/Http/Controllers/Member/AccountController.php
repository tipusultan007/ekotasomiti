<?php

namespace App\Http\Controllers\Member;

use App\Http\Controllers\Controller;
use App\Models\Account;
use App\Models\AuditLog;
use App\Models\Member;
use App\Services\AccountService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** Member accounts (passbooks) that hold savings accounts and loans. */
class AccountController extends Controller
{
    public function __construct(private AccountService $accounts)
    {
    }

    /** All member accounts, with filters (number/member, area, status, what they hold). */
    public function index(Request $request)
    {
        $this->authorize('viewAny', Member::class);

        $user = $request->user();
        $officerAreas = $user->isFieldOfficer() ? $user->officerAreaIds() : null;
        $activeLoan = Account::ACTIVE_LOAN_STATUSES;

        $query = Account::query()
            ->with(['member:id,name,mobile,area_id', 'area:id,name,code'])
            ->withCount([
                'savingsAccounts as active_savings_count' => fn ($q) => $q->where('status', 'active'),
                'loans as active_loans_count' => fn ($q) => $q->whereIn('status', $activeLoan),
            ])
            ->withSum(['savingsAccounts as savings_balance' => fn ($q) => $q->where('status', 'active')], 'current_balance')
            ->withSum(['loans as loan_outstanding' => fn ($q) => $q->whereIn('status', $activeLoan)], 'outstanding');

        if ($officerAreas !== null) {
            $query->whereIn('area_id', $officerAreas);
        }

        if ($request->filled('search')) {
            $term = trim($request->input('search'));
            $query->where(function ($q) use ($term) {
                $q->whereNumber($term)
                    ->orWhereHas('member', fn ($m) => $m->where('name', 'like', "%{$term}%")
                        ->orWhere('name_bn', 'like', "%{$term}%")
                        ->orWhere('mobile', 'like', "%{$term}%"));
            });
        }

        if ($request->filled('area_id')) {
            $query->where('area_id', $request->integer('area_id'));
        }

        if (in_array($request->input('status'), ['active', 'closed'], true)) {
            $query->where('status', $request->input('status'));
        }

        // What the account holds right now (active products only).
        $hasSavings = fn ($q) => $q->where('status', 'active');
        $hasLoan = fn ($q) => $q->whereIn('status', $activeLoan);
        match ($request->input('holds')) {
            'savings' => $query->whereHas('savingsAccounts', $hasSavings)->whereDoesntHave('loans', $hasLoan),
            'loan' => $query->whereHas('loans', $hasLoan)->whereDoesntHave('savingsAccounts', $hasSavings),
            'both' => $query->whereHas('savingsAccounts', $hasSavings)->whereHas('loans', $hasLoan),
            'any_loan' => $query->whereHas('loans', $hasLoan),
            'empty' => $query->whereDoesntHave('savingsAccounts', $hasSavings)->whereDoesntHave('loans', $hasLoan),
            default => null,
        };

        if ($request->filled('opened_from')) {
            $query->whereDate('opened_at', '>=', $request->date('opened_from'));
        }
        if ($request->filled('opened_to')) {
            $query->whereDate('opened_at', '<=', $request->date('opened_to'));
        }

        $statsBase = (clone $query)->withoutEagerLoads();
        $ids = (clone $statsBase)->reorder()->select('accounts.id');
        $stats = [
            'total' => (clone $statsBase)->count(),
            'active' => (clone $statsBase)->where('status', 'active')->count(),
            'withLoan' => (clone $statsBase)->whereHas('loans', $hasLoan)->count(),
            'savingsBalance' => (float) \App\Models\SavingsAccount::whereIn('account_id', $ids)->where('status', 'active')->sum('current_balance'),
            'loanOutstanding' => (float) \App\Models\Loan::whereIn('account_id', $ids)->whereIn('status', $activeLoan)->sum('outstanding'),
        ];

        $sort = $request->input('sort', 'number');
        match ($sort) {
            'newest' => $query->orderByDesc('opened_at')->orderByDesc('id'),
            'member' => $query->orderBy(Member::select('name')->whereColumn('members.id', 'accounts.member_id')),
            default => $query->orderBy(\App\Models\Area::select('name')->whereColumn('areas.id', 'accounts.area_id'))->orderBy('account_no'),
        };

        return view('accounts.index', [
            'accounts' => $query->paginate(25)->withQueryString(),
            'areas' => \App\Models\Area::when($officerAreas !== null, fn ($q) => $q->whereIn('id', $officerAreas))->orderBy('name')->get(['id', 'name', 'code']),
            'stats' => $stats,
        ]);
    }

    /** Choices for the account picker on savings / loan forms. */
    public function forMember(Request $request, Member $member): JsonResponse
    {
        $this->authorize('view', $member);

        $areaId = $request->integer('area_id') ?: $member->area_id;

        return response()->json([
            'accounts' => $this->accounts->choicesFor($member),
            'member_area_id' => $member->area_id,
            'next_no' => Account::formatNumber($this->accounts->previewNext($areaId)),
        ]);
    }

    /**
     * Next free number in an area and, when `no` is given, whether that number is
     * still free there (live check for hand-typed numbers).
     */
    public function checkNumber(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Member::class);

        $data = $request->validate(['area_id' => 'nullable|integer', 'no' => 'nullable|integer|min:1']);
        $areaId = $data['area_id'] ?? null;
        $allowed = $request->user()->restrictedAreaIds();
        abort_if($allowed !== null && ! in_array((int) $areaId, $allowed, true), 403);

        return response()->json([
            'next_no' => Account::formatNumber($this->accounts->previewNext($areaId)),
            'available' => isset($data['no']) ? $this->accounts->isAvailable($areaId, (int) $data['no']) : null,
        ]);
    }

    public function show(Account $account)
    {
        $this->authorize('view', $account->member);

        $account->load([
            'member', 'area',
            'savingsAccounts' => fn ($q) => $q->with('program:id,name')->orderByDesc('status')->orderBy('opening_date'),
            'loans' => fn ($q) => $q->with('product:id,name')->orderBy('disbursement_date'),
        ]);

        return view('accounts.show', [
            'account' => $account,
            'canClose' => $account->status === 'active' && ! $account->hasActiveProducts(),
        ]);
    }

    public function close(Account $account)
    {
        $this->authorize('update', $account->member);

        $before = $account->toArray();
        $this->accounts->close($account);
        AuditLog::record('account.closed', $account, $before, $account->fresh()->toArray());

        return redirect()->route('accounts.show', $account)
            ->with('success', __('Account :no closed.', ['no' => $account->display_no]));
    }
}
