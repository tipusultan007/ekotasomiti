<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ApiReportsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);
    }

    public function test_admin_can_fetch_all_mobile_report_endpoints(): void
    {
        $admin = User::where('email', 'admin@ekota.com')->first();
        Sanctum::actingAs($admin);

        $this->getJson('/api/reports/summary')
            ->assertOk()
            ->assertJsonStructure(['date_from', 'date_to', 'summary', 'savings_by_program', 'loan_by_product']);

        $this->getJson('/api/reports/savings')
            ->assertOk()
            ->assertJsonStructure(['date_from', 'date_to', 'summary', 'area_wise']);

        $this->getJson('/api/reports/loans')
            ->assertOk()
            ->assertJsonStructure(['date_from', 'date_to', 'summary', 'area_wise']);

        $this->getJson('/api/reports/members')
            ->assertOk()
            ->assertJsonStructure(['summary', 'members', 'meta']);

        $this->getJson('/api/reports/areas')
            ->assertOk()
            ->assertJsonStructure(['areas']);

        $this->getJson('/api/reports/officers')
            ->assertOk()
            ->assertJsonStructure(['officers']);

        $this->getJson('/api/reports/cash')
            ->assertOk()
            ->assertJsonStructure(['date_from', 'date_to', 'summary', 'transactions']);

        $this->getJson('/api/reports/sheet?type=savings&frequency=daily')
            ->assertOk()
            ->assertJsonStructure(['month', 'days_in_month', 'type', 'frequency', 'account_count', 'grand_total', 'rows']);
    }

    public function test_field_officer_is_scoped_and_cannot_access_cash_report(): void
    {
        $officer = $this->officerUser();
        Sanctum::actingAs($officer);

        $this->getJson('/api/reports/summary')->assertOk();
        $this->getJson('/api/reports/savings')->assertOk();
        $this->getJson('/api/reports/loans')->assertOk();
        $this->getJson('/api/reports/members')->assertOk();
        $this->getJson('/api/reports/areas')->assertOk();
        $this->getJson('/api/reports/officers')
            ->assertOk()
            ->assertJsonCount(1, 'officers');

        $this->getJson('/api/reports/cash')->assertForbidden();
    }
}
