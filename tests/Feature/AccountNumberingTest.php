<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Area;
use App\Models\LoanApplication;
use App\Models\LoanProduct;
use App\Models\Member;
use App\Models\SavingsAccount;
use App\Models\SavingsProgram;
use App\Models\User;
use App\Services\AccountService;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

/** Member accounts: per-area numbers shared by savings and loans. */
class AccountNumberingTest extends TestCase
{
    use RefreshDatabase;

    protected User $admin;
    protected Area $collegeRoad;
    protected Area $agrabad;
    protected SavingsProgram $program;
    protected AccountService $accounts;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);

        $this->admin = User::where('email', 'admin@ekota.com')->first();
        $this->actingAs($this->admin);
        $this->collegeRoad = Area::create(['code' => 'T-CR', 'name' => 'College Road', 'status' => 'active']);
        $this->agrabad = Area::create(['code' => 'T-AG', 'name' => 'Agrabad', 'status' => 'active']);
        $this->program = SavingsProgram::first();
        $this->accounts = app(AccountService::class);
    }

    private function member(string $name, Area $area): Member
    {
        return Member::create([
            'name' => $name,
            'membership_date' => now()->toDateString(),
            'gender' => 'male',
            'mobile' => '017' . random_int(10000000, 99999999),
            'area_id' => $area->id,
            'status' => 'active',
            'created_by' => $this->admin->id,
        ]);
    }

    private function openApplication(Account $account): LoanApplication
    {
        $product = LoanProduct::first();

        return LoanApplication::create([
            'account_id' => $account->id,
            'application_no' => 'APP-' . uniqid(),
            'member_id' => $account->member_id,
            'loan_product_id' => $product->id,
            'requested_amount' => 10000,
            'requested_term' => 10,
            'area_id' => $account->area_id,
            'application_date' => now()->toDateString(),
            'status' => 'approved',
            'created_by' => $this->admin->id,
        ]);
    }

    public function test_numbers_are_counted_per_area(): void
    {
        $tipu = $this->accounts->open($this->member('Tipu Sultan', $this->collegeRoad), $this->collegeRoad->id);
        $sajal = $this->accounts->open($this->member('Sajal', $this->agrabad), $this->agrabad->id);
        $rina = $this->accounts->open($this->member('Rina', $this->collegeRoad), $this->collegeRoad->id);

        $this->assertSame('00001', $tipu->display_no);
        $this->assertSame('00001', $sajal->display_no);
        $this->assertSame('00002', $rina->display_no);
    }

    public function test_savings_and_loan_share_one_account_number(): void
    {
        $member = $this->member('Tipu Sultan', $this->collegeRoad);

        $this->post(route('savings.accounts.store'), [
            'member_id' => $member->id,
            'savings_program_id' => $this->program->id,
            'opening_date' => now()->toDateString(),
        ])->assertSessionHasNoErrors();

        $account = $member->accounts()->sole();
        $savings = SavingsAccount::where('member_id', $member->id)->sole();
        $this->assertSame($account->id, $savings->account_id);
        $this->assertSame('00001', $savings->account_no);

        // A loan application chosen into the same account keeps the number.
        $application = $this->openApplication($this->accounts->resolve($member, $account->id));
        $this->assertSame($account->id, $application->account_id);
        $this->assertSame(1, $member->accounts()->count());
    }

    public function test_only_one_active_loan_per_account(): void
    {
        $account = $this->accounts->open($this->member('Tipu Sultan', $this->collegeRoad), $this->collegeRoad->id);
        $this->openApplication($account);

        $this->expectException(ValidationException::class);
        $this->accounts->assertCanAddLoan($account);
    }

    public function test_same_savings_program_twice_in_one_account_is_rejected(): void
    {
        $member = $this->member('Tipu Sultan', $this->collegeRoad);
        $payload = [
            'member_id' => $member->id,
            'savings_program_id' => $this->program->id,
            'opening_date' => now()->toDateString(),
        ];

        $this->post(route('savings.accounts.store'), $payload)->assertSessionHasNoErrors();
        $account = $member->accounts()->sole();

        $this->post(route('savings.accounts.store'), $payload + ['account_id' => $account->id])
            ->assertSessionHasErrors('account_id');

        // Without an account the second program opens a new account with the next number.
        $this->post(route('savings.accounts.store'), $payload)->assertSessionHasNoErrors();
        $this->assertSame(['00001', '00002'], $member->accounts()->orderBy('account_no')->get()->pluck('display_no')->all());
    }

    public function test_manual_number_must_be_free_and_is_skipped_later(): void
    {
        $first = $this->member('Paper Passbook', $this->collegeRoad);
        $this->accounts->open($first, $this->collegeRoad->id, 2);

        try {
            $this->accounts->open($this->member('Clash', $this->collegeRoad), $this->collegeRoad->id, 2);
            $this->fail('A used number was accepted.');
        } catch (ValidationException $e) {
            $this->assertArrayHasKey('new_account_no', $e->errors());
        }

        $a = $this->accounts->open($this->member('Next One', $this->collegeRoad), $this->collegeRoad->id);
        $b = $this->accounts->open($this->member('Next Two', $this->collegeRoad), $this->collegeRoad->id);
        $this->assertSame([1, 3], [$a->account_no, $b->account_no]);
    }

    public function test_account_of_another_member_cannot_be_used(): void
    {
        $account = $this->accounts->open($this->member('Owner', $this->collegeRoad), $this->collegeRoad->id);

        $this->expectException(ValidationException::class);
        $this->accounts->resolve($this->member('Someone Else', $this->collegeRoad), $account->id);
    }

    public function test_account_closes_only_when_nothing_is_active(): void
    {
        $account = $this->accounts->open($this->member('Tipu Sultan', $this->collegeRoad), $this->collegeRoad->id);
        $application = $this->openApplication($account);

        $this->post(route('accounts.close', $account))->assertSessionHasErrors('account');
        $this->assertSame('active', $account->fresh()->status);

        $application->update(['status' => 'cancelled']);
        $this->post(route('accounts.close', $account))->assertRedirect(route('accounts.show', $account));
        $this->assertSame('closed', $account->fresh()->status);

        // A closed account takes nothing new, and its number is not reissued.
        $this->expectException(ValidationException::class);
        $this->accounts->resolve($account->member, $account->id);
    }

    public function test_picker_endpoint_and_account_page(): void
    {
        $member = $this->member('Tipu Sultan', $this->collegeRoad);
        $account = $this->accounts->open($member, $this->collegeRoad->id);

        $this->getJson(route('members.accounts', $member))
            ->assertOk()
            ->assertJsonPath('accounts.0.account_no', '00001')
            ->assertJsonPath('next_no', '00002');

        $this->get(route('accounts.show', $account))->assertOk()->assertSee('00001')->assertSee('Tipu Sultan');

        \Laravel\Sanctum\Sanctum::actingAs($this->admin);
        $this->getJson('/api/members/' . $member->id . '/accounts')
            ->assertOk()
            ->assertJsonPath('data.accounts.0.account_no', '00001')
            ->assertJsonPath('data.accounts.0.has_active_loan', false)
            ->assertJsonPath('data.member_area_id', $member->area_id);

        $list = $this->getJson('/api/members?search=Tipu')->assertOk()->json('data');
        $this->assertSame('00001', collect($list)->firstWhere('id', $member->id)['account_numbers']);
        $this->getJson('/api/members/' . $member->id)->assertOk()->assertJsonPath('member.account_numbers', '00001');
    }

    public function test_new_account_number_is_prefilled_and_typed_numbers_are_checked(): void
    {
        $this->accounts->open($this->member('Existing', $this->collegeRoad), $this->collegeRoad->id); // 00001
        $member = $this->member('Tipu Sultan', $this->collegeRoad);
        $payload = [
            'member_id' => $member->id,
            'savings_program_id' => $this->program->id,
            'area_id' => $this->collegeRoad->id,
            'opening_date' => now()->toDateString(),
        ];

        // Pre-fill: the next free number, and a live check for a typed one.
        $this->getJson(route('accounts.check-number', ['area_id' => $this->collegeRoad->id, 'no' => 1]))
            ->assertOk()->assertJson(['next_no' => '00002', 'available' => false]);
        $this->getJson(route('accounts.check-number', ['area_id' => $this->collegeRoad->id, 'no' => 7]))
            ->assertJson(['available' => true]);
        $this->getJson('/api/accounts/check-number?area_id=' . $this->collegeRoad->id . '&no=1')
            ->assertOk()->assertJsonPath('data.next_no', '00002')->assertJsonPath('data.available', false);

        // A typed number that is already used is rejected.
        $this->post(route('savings.accounts.store'), $payload + ['new_account_no' => 1, 'suggested_account_no' => 2])
            ->assertSessionHasErrors('new_account_no');

        // A free typed number (paper passbook) is kept.
        $this->post(route('savings.accounts.store'), $payload + ['new_account_no' => 7, 'suggested_account_no' => 2])
            ->assertSessionHasNoErrors();
        $this->assertSame(7, $member->accounts()->sole()->account_no);

        // Submitting the untouched suggestion takes the next free number, even if
        // someone else took the suggested one in the meantime.
        $other = $this->member('Rina', $this->collegeRoad);
        $this->accounts->open($this->member('Took 00002 first', $this->collegeRoad), $this->collegeRoad->id);
        $this->post(route('savings.accounts.store'), ['member_id' => $other->id] + $payload + ['new_account_no' => 2, 'suggested_account_no' => 2])
            ->assertSessionHasNoErrors();
        $this->assertSame(3, $other->accounts()->sole()->account_no);
    }

    public function test_accounts_page_lists_and_filters_accounts(): void
    {
        $tipu = $this->member('Tipu Sultan', $this->collegeRoad);
        $sajal = $this->member('Sajal Das', $this->agrabad);
        $this->accounts->open($sajal, $this->agrabad->id); // nothing in it
        $this->post(route('savings.accounts.store'), [
            'member_id' => $tipu->id,
            'savings_program_id' => $this->program->id,
            'opening_date' => now()->toDateString(),
        ])->assertSessionHasNoErrors();

        $this->get(route('accounts.index'))->assertOk()->assertSee('Tipu Sultan')->assertSee('Sajal Das');

        $this->get(route('accounts.index', ['area_id' => $this->agrabad->id]))
            ->assertOk()->assertSee('Sajal Das')->assertDontSee('Tipu Sultan');
        $this->get(route('accounts.index', ['holds' => 'savings']))
            ->assertOk()->assertSee('Tipu Sultan')->assertDontSee('Sajal Das');
        $this->get(route('accounts.index', ['holds' => 'empty']))
            ->assertOk()->assertSee('Sajal Das')->assertDontSee('Tipu Sultan');
        $this->get(route('accounts.index', ['search' => '00001', 'area_id' => $this->collegeRoad->id]))
            ->assertOk()->assertSee('Tipu Sultan')->assertDontSee('Sajal Das');
        $this->get(route('accounts.index', ['search' => 'Sajal']))
            ->assertOk()->assertSee('Sajal Das')->assertDontSee('Tipu Sultan')
            ->assertViewHas('stats', fn ($s) => $s['total'] === 1 && $s['savingsBalance'] == 0);
    }
}
