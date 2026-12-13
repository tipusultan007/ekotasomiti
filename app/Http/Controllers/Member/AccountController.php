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
