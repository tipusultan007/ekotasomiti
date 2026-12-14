<?php

namespace App\Services;

use App\Models\Account;
use App\Models\AccountSequence;
use App\Models\Member;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Opens member accounts and enforces what an account may hold.
 *
 * Rules (agreed with the client):
 * - numbers are counted per area and never reused;
 * - one active loan (or open loan application) per account;
 * - one active savings account per savings program per account;
 * - an account is closed by hand, and only when nothing in it is active.
 */
class AccountService
{
    /**
     * The account a new product goes into: the chosen existing account, or a new
     * one in $areaId (default: the member's area) when $accountId is empty.
     *
     * @param  string  $field  form field that errors are reported on
     */
    public function resolve(Member $member, ?int $accountId, ?int $areaId = null, ?int $manualNo = null, string $field = 'account_id'): Account
    {
        if (! $accountId) {
            return $this->open($member, $areaId ?? $member->area_id, $manualNo, $field);
        }

        $account = Account::whereKey($accountId)->lockForUpdate()->first();

        if (! $account || $account->member_id !== $member->id) {
            throw ValidationException::withMessages([$field => __('The selected account does not belong to this member.')]);
        }

        if ($account->status !== 'active') {
            throw ValidationException::withMessages([$field => __('Account :no is closed.', ['no' => $account->display_no])]);
        }

        return $account;
    }

    public function open(Member $member, ?int $areaId, ?int $manualNo = null, string $field = 'account_id'): Account
    {
        return DB::transaction(function () use ($member, $areaId, $manualNo, $field) {
            $seq = $this->sequence($areaId);

            if ($manualNo !== null) {
                if ($manualNo < 1 || Account::withoutGlobalScope('user_areas')->where('area_id', $areaId)->where('account_no', $manualNo)->exists()) {
                    throw ValidationException::withMessages([
                        'new_account_no' => __('Account number :no is already used in this area.', ['no' => Account::formatNumber($manualNo)]),
                    ]);
                }
                $number = $manualNo;
            } else {
                $number = $this->nextFree($areaId, $seq->last_number);
                $seq->update(['last_number' => $number]);
            }

            return Account::create([
                'member_id' => $member->id,
                'area_id' => $areaId,
                'account_no' => $number,
                'status' => 'active',
                'opened_at' => now()->toDateString(),
                'created_by' => auth()->id(),
            ]);
        });
    }

    /**
     * The hand-typed number from a form, or null to take the next free one. A number
     * equal to the pre-filled suggestion counts as "next free", so two people opening
     * accounts at the same time do not clash over the same suggestion.
     */
    public static function manualNumber(array $data): ?int
    {
        $typed = $data['new_account_no'] ?? null;
        if ($typed === null || $typed === '') {
            return null;
        }

        $suggested = $data['suggested_account_no'] ?? null;

        return ($suggested !== null && $suggested !== '' && (int) $suggested === (int) $typed) ? null : (int) $typed;
    }

    public function isAvailable(?int $areaId, int $number): bool
    {
        return $number > 0 && ! Account::withoutGlobalScope('user_areas')->where('area_id', $areaId)->where('account_no', $number)->exists();
    }

    /** The number the next new account in this area would get (for display only). */
    public function previewNext(?int $areaId): int
    {
        $last = (int) AccountSequence::where('key', $this->key($areaId))->value('last_number');

        return $this->nextFree($areaId, $last);
    }

    public function assertCanAddLoan(Account $account, ?int $ignoreApplicationId = null, string $field = 'account_id'): void
    {
        $busy = $account->loans()->whereIn('status', Account::ACTIVE_LOAN_STATUSES)->exists()
            || $account->loanApplications()
                ->whereIn('status', Account::OPEN_APPLICATION_STATUSES)
                ->when($ignoreApplicationId, fn ($q) => $q->whereKeyNot($ignoreApplicationId))
                ->exists();

        if ($busy) {
            throw ValidationException::withMessages([
                $field => __('Account :no already has an active loan. Choose another account or open a new one.', ['no' => $account->display_no]),
            ]);
        }
    }

    public function assertCanAddSavings(Account $account, int $programId, string $field = 'account_id'): void
    {
        if ($account->savingsAccounts()->where('savings_program_id', $programId)->where('status', 'active')->exists()) {
            throw ValidationException::withMessages([
                $field => __('Account :no already has this savings program. Choose another account or open a new one.', ['no' => $account->display_no]),
            ]);
        }
    }

    public function close(Account $account): void
    {
        if ($account->hasActiveProducts()) {
            throw ValidationException::withMessages([
                'account' => __('Close every savings account and loan in account :no first.', ['no' => $account->display_no]),
            ]);
        }

        $account->update(['status' => 'closed', 'closed_at' => now()->toDateString()]);
    }

    /** Active accounts a new product can go into, with what each holds (for pickers). */
    public function choicesFor(Member $member): array
    {
        return $member->accounts()->active()->with('area:id,name')->get()
            ->map(fn (Account $a) => [
                'id' => $a->id,
                'account_no' => $a->display_no,
                'area_id' => $a->area_id,
                'area' => $a->area?->name,
                'products' => $a->productSummary(),
                'has_active_loan' => $a->loans()->whereIn('status', Account::ACTIVE_LOAN_STATUSES)->exists()
                    || $a->loanApplications()->whereIn('status', Account::OPEN_APPLICATION_STATUSES)->exists(),
            ])->values()->all();
    }

    private function sequence(?int $areaId): AccountSequence
    {
        $key = $this->key($areaId);
        $seq = AccountSequence::where('key', $key)->lockForUpdate()->first();

        if (! $seq) {
            AccountSequence::insertOrIgnore([
                'key' => $key, 'prefix' => '', 'last_number' => 0, 'length' => Account::numberLength(),
                'created_at' => now(), 'updated_at' => now(),
            ]);
            $seq = AccountSequence::where('key', $key)->lockForUpdate()->first();
        }

        return $seq;
    }

    /** Next number after $last that no account in the area uses (manual numbers are skipped). */
    private function nextFree(?int $areaId, int $last): int
    {
        $taken = Account::withoutGlobalScope('user_areas')->where('area_id', $areaId)->where('account_no', '>', $last)
            ->orderBy('account_no')->pluck('account_no')->all();

        $number = $last + 1;
        foreach ($taken as $used) {
            if ($used > $number) {
                break;
            }
            $number = $used + 1;
        }

        return $number;
    }

    private function key(?int $areaId): string
    {
        return 'account_area_' . ($areaId ?? 0);
    }
}
