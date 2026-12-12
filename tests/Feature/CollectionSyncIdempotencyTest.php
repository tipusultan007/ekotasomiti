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
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

/**
 * The mobile app retries /api/collection/sync after timeouts. A retried batch
 * carrying the same local_id must not post the collection twice.
 */
class CollectionSyncIdempotencyTest extends TestCase
{
    use RefreshDatabase;

    public function test_retried_batch_with_same_local_id_does_not_duplicate(): void
    {
        $account = $this->makeAccount();

        Sanctum::actingAs(User::where('email', 'admin@ekota.com')->first());

        $payload = ['collections' => [[
            'local_id' => 'device-abc-123',
            'type' => 'savings',
            'account_id' => $account->id,
            'amount' => 100,
            'txn_date' => now()->toDateString(),
        ]]];

        $this->postJson('/api/collection/sync', $payload)
            ->assertOk()
            ->assertJsonPath('synced_count', 1);

        $this->postJson('/api/collection/sync', $payload)
            ->assertOk()
            ->assertJsonPath('synced_count', 1)
            ->assertJsonPath('results.0.duplicate', true);

        $this->assertSame(1, SavingsTransaction::where('savings_account_id', $account->id)
            ->where('reference', 'offline:device-abc-123')
            ->count());
    }

    /**
     * Online deposit timed out on the phone after the server saved it, so the app
     * queued it offline with the SAME local_id; the later sync must not re-post it.
     */
    public function test_direct_deposit_then_queued_retry_does_not_duplicate(): void
    {
        $account = $this->makeAccount();

        Sanctum::actingAs(User::where('email', 'admin@ekota.com')->first());

        $deposit = [
            'local_id' => 'device-xyz-789',
            'account_id' => $account->id,
            'amount' => 250,
            'txn_date' => now()->toDateString(),
        ];

        $first = $this->postJson('/api/collection/savings/deposit', $deposit)
            ->assertOk()
            ->assertJsonPath('duplicate', false);

        // Same request retried directly.
        $this->postJson('/api/collection/savings/deposit', $deposit)
            ->assertOk()
            ->assertJsonPath('duplicate', true)
            ->assertJsonPath('transaction.id', $first->json('transaction.id'));

        // Same collection arriving later through the offline batch.
        $this->postJson('/api/collection/sync', ['collections' => [[
            'local_id' => 'device-xyz-789',
            'type' => 'savings',
            'account_id' => $account->id,
            'amount' => 250,
            'txn_date' => now()->toDateString(),
        ]]])
            ->assertOk()
            ->assertJsonPath('results.0.duplicate', true);

        $this->assertSame(1, SavingsTransaction::where('savings_account_id', $account->id)
            ->where('reference', 'offline:device-xyz-789')
            ->count());
    }

    protected function makeAccount(): SavingsAccount
    {
        $this->seed(DatabaseSeeder::class);

        $admin = User::where('email', 'admin@ekota.com')->first();
        $area = Area::first();
        $officer = User::officers()->first();

        $member = Member::create([
            'member_no' => 'MB-SYNC-01',
            'name' => 'Sync Member',
            'mobile' => '01900000000',
            'area_id' => $area->id,
            'field_officer_id' => $officer->id,
            'status' => 'active',
            'membership_date' => now()->toDateString(),
            'created_by' => $admin->id,
        ]);

        $account = SavingsAccount::create([
            'account_no' => 'SAV-SYNC-01',
            'member_id' => $member->id,
            'savings_program_id' => SavingsProgram::first()->id,
            'area_id' => $area->id,
            'field_officer_id' => $officer->id,
            'status' => 'active',
            'opening_date' => now()->toDateString(),
            'current_balance' => 0,
            'created_by' => $admin->id,
        ]);

        return $account;
    }
}
