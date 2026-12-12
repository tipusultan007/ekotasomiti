<?php

namespace Tests\Feature;

use App\Models\Area;
use App\Models\Member;
use App\Models\SavingsAccount;
use App\Models\SavingsProgram;
use App\Models\SavingsTransaction;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

/**
 * Web financial forms carry a one-time `_idempotency_key`; the server must
 * reject a second submission of the same form without posting it again.
 */
class WebFormIdempotencyTest extends TestCase
{
    use RefreshDatabase;

    protected User $admin;

    protected SavingsAccount $account;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);

        $this->admin = User::where('email', 'admin@ekota.com')->first();
        $area = Area::first();
        $officer = $this->officerUser();

        $member = Member::create([
            'member_no' => 'MB-IDEM-01',
            'name' => 'Idempotency Member',
            'mobile' => '01900000001',
            'area_id' => $area->id,
            'field_officer_id' => $officer->id,
            'status' => 'active',
            'membership_date' => now()->toDateString(),
            'created_by' => $this->admin->id,
        ]);

        $this->account = SavingsAccount::create([
            'account_no' => 'SAV-IDEM-01',
            'member_id' => $member->id,
            'savings_program_id' => SavingsProgram::first()->id,
            'area_id' => $area->id,
            'field_officer_id' => $officer->id,
            'status' => 'active',
            'opening_date' => now()->toDateString(),
            'current_balance' => 0,
            'created_by' => $this->admin->id,
        ]);
    }

    protected function depositPayload(string $key, array $overrides = []): array
    {
        return array_merge([
            'account_id' => $this->account->id,
            'amount' => 250,
            'txn_date' => now()->toDateString(),
            '_idempotency_key' => $key,
        ], $overrides);
    }

    protected function depositCount(): int
    {
        return SavingsTransaction::where('savings_account_id', $this->account->id)
            ->where('type', 'deposit')
            ->count();
    }

    public function test_resubmitting_the_same_form_posts_only_once(): void
    {
        $key = (string) Str::uuid();
        $this->actingAs($this->admin);

        $this->post(route('collection.savings.store', 'all'), $this->depositPayload($key))
            ->assertSessionHasNoErrors()
            ->assertSessionHas('success');

        $this->assertSame(1, $this->depositCount());

        // Same form submitted again (double-click / back + resubmit).
        $this->post(route('collection.savings.store', 'all'), $this->depositPayload($key))
            ->assertRedirect()
            ->assertSessionHas('warning');

        $this->assertSame(1, $this->depositCount());
        $this->assertEquals(250, (float) $this->account->fresh()->current_balance);
    }

    public function test_duplicate_ajax_submission_returns_conflict(): void
    {
        $key = (string) Str::uuid();
        $this->actingAs($this->admin);

        $this->postJson(route('collection.savings.store', 'all'), $this->depositPayload($key));
        $this->postJson(route('collection.savings.store', 'all'), $this->depositPayload($key))
            ->assertStatus(409)
            ->assertJsonPath('duplicate', true);

        $this->assertSame(1, $this->depositCount());
    }

    public function test_failed_submission_releases_the_key_for_retry(): void
    {
        $key = (string) Str::uuid();
        $this->actingAs($this->admin);

        // Invalid amount → validation error, nothing posted, key released.
        $this->post(route('collection.savings.store', 'all'), $this->depositPayload($key, ['amount' => 0]))
            ->assertSessionHasErrors('amount');
        $this->assertDatabaseCount('idempotency_keys', 0);

        // Corrected form with the same key succeeds.
        $this->post(route('collection.savings.store', 'all'), $this->depositPayload($key))
            ->assertSessionHas('success');

        $this->assertSame(1, $this->depositCount());
    }

    public function test_different_keys_are_independent_submissions(): void
    {
        $this->actingAs($this->admin);

        $this->post(route('collection.savings.store', 'all'), $this->depositPayload((string) Str::uuid(), ['amount' => 100]));
        $this->post(route('collection.savings.store', 'all'), $this->depositPayload((string) Str::uuid(), ['amount' => 200]));

        $this->assertSame(2, $this->depositCount());
    }

    public function test_financial_forms_render_an_idempotency_key(): void
    {
        $this->actingAs($this->admin)
            ->get(route('collection.savings.list'))
            ->assertOk()
            ->assertSee('name="_idempotency_key"', false);
    }
}
