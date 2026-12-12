<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MobileTokenTest extends TestCase
{
    use RefreshDatabase;

    protected User $officer;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);

        $this->officer = $this->officerUser();
        $this->officer->update(['phone' => '01811111111', 'password' => bcrypt('secret123'), 'is_active' => true]);
    }

    protected function login(string $device): string
    {
        return $this->postJson('/api/auth/login', [
            'phone' => '01811111111',
            'password' => 'secret123',
            'device_name' => $device,
        ])->assertOk()->json('token');
    }

    public function test_login_issues_named_expiring_token_per_device(): void
    {
        $this->login('android-phone1');
        $this->login('android-phone1'); // re-login on the same phone replaces its token
        $this->login('android-phone2');

        $tokens = $this->officer->tokens()->get();
        $this->assertCount(2, $tokens);
        $this->assertEqualsCanonicalizing(['android-phone1', 'android-phone2'], $tokens->pluck('name')->all());
        $this->assertNotNull($tokens->first()->expires_at);
        $this->assertTrue($tokens->first()->expires_at->isFuture());
    }

    public function test_admin_can_revoke_a_device_token(): void
    {
        $token = $this->login('android-lost');
        $this->getJson('/api/auth/me', ['Authorization' => "Bearer $token"])->assertOk();

        $admin = User::where('email', 'admin@ekota.com')->first();
        $record = $this->officer->tokens()->first();

        $this->actingAs($admin)
            ->delete(route('users.tokens.destroy', [$this->officer, $record->id]))
            ->assertRedirect()
            ->assertSessionHas('success');

        $this->assertSame(0, $this->officer->tokens()->count());

        // Fresh app instance so the guard does not reuse the previously resolved user.
        $this->refreshApplication();
        $this->getJson('/api/auth/me', ['Authorization' => "Bearer $token"])->assertUnauthorized();
    }

    public function test_deactivating_user_revokes_all_tokens(): void
    {
        $this->login('android-a');
        $this->login('android-b');

        $admin = User::where('email', 'admin@ekota.com')->first();

        $this->actingAs($admin)->put(route('users.update', $this->officer), [
            'name' => $this->officer->name,
            'email' => $this->officer->email,
            'phone' => $this->officer->phone,
            'is_active' => 0,
        ])->assertSessionHasNoErrors();

        $this->assertSame(0, $this->officer->tokens()->count());
    }

    public function test_user_edit_page_lists_devices(): void
    {
        $this->login('android-listed');
        $admin = User::where('email', 'admin@ekota.com')->first();

        $this->actingAs($admin)
            ->get(route('users.edit', $this->officer))
            ->assertOk()
            ->assertSee('android-listed');
    }
}
