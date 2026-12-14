<?php

namespace Tests\Feature;

use App\Models\Area;
use App\Models\Member;
use App\Models\SavingsAccount;
use App\Models\SavingsProgram;
use App\Models\User;
use App\Services\AccountService;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/** A user with assigned areas sees and changes only those areas, everywhere. */
class AreaRestrictionTest extends TestCase
{
    use RefreshDatabase;

    protected User $superAdmin;
    protected Area $mine;
    protected Area $other;
    protected Member $myMember;
    protected Member $otherMember;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);

        // The seeder has no plain admin role; the app treats `admin` like a super admin
        // with user management, so add one for these tests.
        \Spatie\Permission\Models\Role::firstOrCreate(['name' => 'admin'])
            ->syncPermissions(\Spatie\Permission\Models\Permission::all());
        app(\Spatie\Permission\PermissionRegistrar::class)->forgetCachedPermissions();

        $this->superAdmin = User::where('email', 'admin@ekota.com')->first();
        $this->actingAs($this->superAdmin);

        $this->mine = Area::create(['code' => 'T-MY', 'name' => 'Zeta Mine', 'status' => 'active']);
        $this->other = Area::create(['code' => 'T-OT', 'name' => 'Zeta Other', 'status' => 'active']);
        $this->myMember = $this->member('Mina Inside', $this->mine);
        $this->otherMember = $this->member('Otto Outside', $this->other);

        $program = SavingsProgram::where('frequency', 'daily')->first() ?? SavingsProgram::first();
        foreach ([$this->myMember, $this->otherMember] as $member) {
            $this->post(route('savings.accounts.store'), [
                'member_id' => $member->id,
                'savings_program_id' => $program->id,
                'opening_date' => now()->toDateString(),
            ])->assertSessionHasNoErrors();
        }
    }

    private function member(string $name, Area $area): Member
    {
        return Member::create([
            'name' => $name,
            'membership_date' => now()->toDateString(),
            'gender' => 'male',
            'mobile' => '018' . random_int(10000000, 99999999),
            'area_id' => $area->id,
            'status' => 'active',
            'created_by' => $this->superAdmin->id,
        ]);
    }

    protected function user(string $role, array $areas = []): User
    {
        $user = User::create([
            'name' => ucfirst($role) . ' ' . uniqid(),
            'email' => uniqid() . '@test.local',
            'phone' => '016' . random_int(10000000, 99999999),
            'password' => Hash::make('secret-pass'),
            'is_active' => true,
        ]);
        $user->assignRole($role);
        $user->areas()->sync(array_map(fn (Area $a) => $a->id, $areas));

        return $user;
    }

    public function test_manager_with_an_area_sees_only_that_area_on_every_page(): void
    {
        $manager = $this->user('manager', [$this->mine]);
        $this->actingAs($manager);

        $this->get(route('members.index'))->assertOk()->assertSee('Mina Inside')->assertDontSee('Otto Outside');
        $this->get(route('accounts.index'))->assertOk()->assertSee('Mina Inside')->assertDontSee('Otto Outside');
        $this->get(route('savings.accounts.index'))->assertOk()->assertSee('Mina Inside')->assertDontSee('Otto Outside');
        $this->get(route('collection.savings.sheet', 'daily'))->assertOk()->assertDontSee('Otto Outside');
        $this->getJson(route('members.search', ['q' => 'Otto']))->assertOk()->assertDontSee('Otto Outside');

        // Area dropdowns only offer the user's own area.
        $this->get(route('members.create'))->assertOk()->assertSee('Zeta Mine')->assertDontSee('Zeta Other');

        // Records in other areas do not exist for this user.
        $this->get(route('members.show', $this->otherMember))->assertNotFound();
        $this->get(route('accounts.show', $this->otherMember->accounts()->withoutGlobalScopes()->first()))->assertNotFound();
        $otherSavings = SavingsAccount::withoutGlobalScopes()->where('member_id', $this->otherMember->id)->first();
        $this->get(route('savings.accounts.transactions', $otherSavings))->assertNotFound();
    }

    public function test_api_is_limited_the_same_way(): void
    {
        $this->actingAs($this->user('manager', [$this->mine]), 'sanctum');

        $names = collect($this->getJson('/api/members?per_page=100')->assertOk()->json('data'))->pluck('name');
        $this->assertContains('Mina Inside', $names);
        $this->assertNotContains('Otto Outside', $names);
        $this->getJson('/api/members/' . $this->otherMember->id)->assertNotFound();
    }

    public function test_records_cannot_be_saved_into_another_area(): void
    {
        $this->actingAs($this->user('manager', [$this->mine]));

        $this->post(route('members.store'), [
            'name' => 'Sneaky Outside',
            'membership_date' => now()->toDateString(),
            'gender' => 'male',
            'mobile' => '01911111111',
            'area_id' => $this->other->id,
            'status' => 'active',
        ]);

        $this->assertDatabaseMissing('members', ['name' => 'Sneaky Outside']);
    }

    public function test_who_is_limited(): void
    {
        // Manager without areas, and super admin even with an area, see everything.
        $this->assertNull($this->user('manager')->restrictedAreaIds());
        $superWithArea = $this->user('super_admin', [$this->mine]);
        $this->assertNull($superWithArea->restrictedAreaIds());

        // Admin with an area is limited; field officer without areas sees nothing.
        $this->assertSame([$this->mine->id], $this->user('admin', [$this->mine])->restrictedAreaIds());
        $this->assertSame([], $this->user('field_officer')->restrictedAreaIds());

        $this->actingAs($this->user('manager'));
        $this->get(route('members.index'))->assertOk()->assertSee('Mina Inside')->assertSee('Otto Outside');
    }

    public function test_limited_editor_keeps_a_users_other_areas(): void
    {
        $officer = $this->user('field_officer', [$this->mine, $this->other]);
        $editor = $this->user('admin', [$this->mine]);

        $officer->syncAreasFrom([], $editor);
        $this->assertSame([$this->other->id], $officer->areas()->withoutGlobalScopes()->pluck('areas.id')->all());

        // Users outside the editor's areas are hidden from user management.
        $stranger = $this->user('field_officer', [$this->other]);
        $this->actingAs($editor);
        $this->get(route('users.edit', $stranger))->assertNotFound();
        $this->get(route('users.index'))->assertOk()->assertDontSee($stranger->name);
    }

    public function test_account_numbers_stay_unique_across_hidden_areas(): void
    {
        $this->actingAs($this->user('manager', [$this->mine]));
        $service = app(AccountService::class);

        // Another area's 00001 is invisible but must not block or confuse this area.
        $this->assertFalse($service->isAvailable($this->mine->id, 1));
        $this->assertFalse($service->isAvailable($this->other->id, 1));
    }

    public function test_every_mobile_app_endpoint_hides_other_areas(): void
    {
        $this->actingAs($this->user('manager', [$this->mine]), 'sanctum');
        $other = $this->otherMember;
        $otherSavings = SavingsAccount::withoutGlobalScopes()->where('member_id', $other->id)->first();

        // Lists, search, sheets, dashboard and reports: nothing from the other area.
        foreach ([
            '/api/areas', '/api/auth/me', '/api/dashboard', '/api/members?per_page=100', '/api/members/search?q=Otto',
            '/api/savings/accounts?per_page=100', '/api/savings/transactions', '/api/loans',
            '/api/collection/savings/daily', '/api/collection/savings/weekly', '/api/collection/savings/monthly',
            '/api/collection/loans/daily', '/api/reports/areas', '/api/reports/members', '/api/reports/savings',
            '/api/reports/sheet', '/api/reports/summary', '/api/reports/collections', '/api/settlements',
        ] as $url) {
            $response = $this->getJson($url);
            $this->assertContains($response->status(), [200, 403], $url);
            $this->assertStringNotContainsString('Otto Outside', $response->getContent(), $url);
            $this->assertStringNotContainsString('Zeta Other', $response->getContent(), $url);
        }

        // Records in the other area are unreachable.
        foreach ([
            '/api/members/' . $other->id,
            '/api/members/' . $other->id . '/accounts',
            '/api/members/' . $other->id . '/documents',
            '/api/savings/accounts/' . $otherSavings->id,
            '/api/savings/accounts/member-details/' . $other->id,
            '/api/loans/applications/member-details/' . $other->id,
            '/api/accounts/check-number?area_id=' . $this->other->id,
        ] as $url) {
            $this->assertContains($this->getJson($url)->status(), [403, 404], $url);
        }

        // Own area still works.
        $this->getJson('/api/members/' . $this->myMember->id)->assertOk();
        $this->getJson('/api/accounts/check-number?area_id=' . $this->mine->id)->assertOk();
    }

    public function test_every_main_web_page_works_for_a_limited_user(): void
    {
        $this->actingAs($this->user('manager', [$this->mine]));

        foreach ([
            '/dashboard', '/members', '/accounts', '/savings/accounts', '/savings/withdrawals', '/savings/deposits',
            '/loans', '/loans/overdue', '/loans/applications', '/collection/savings/daily', '/collection/savings/weekly',
            '/collection/savings/monthly', '/collection/loans/daily', '/collection/loans/weekly', '/collection/loans/monthly',
            '/collection/savings-list', '/collection/loans-list', '/collection/settlements', '/reports',
            '/field-officers', '/users', '/onboarding', '/reports/areas', '/reports/cash', '/reports/collections',
            '/reports/loans', '/reports/members', '/reports/officers', '/reports/savings', '/reports/sheet', '/reports/summary',
        ] as $url) {
            $response = $this->get($url);
            $this->assertContains($response->status(), [200, 302, 403], $url . ' gave ' . $response->status());
            $this->assertStringNotContainsString('Otto Outside', $response->getContent(), $url);
        }
    }
}
