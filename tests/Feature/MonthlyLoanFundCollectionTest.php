<?php

namespace Tests\Feature;

use App\Models\Area;
use App\Models\CashRegister;
use App\Models\Fund;
use App\Models\FundTransaction;
use App\Models\Loan;
use App\Models\LoanApplication;
use App\Models\LoanProduct;
use App\Models\LoanTransaction;
use App\Models\Member;
use App\Models\User;
use App\Services\LoanDisbursementService;
use App\Services\LoanRepaymentService;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MonthlyLoanFundCollectionTest extends TestCase
{
    use RefreshDatabase;

    protected User $admin;
    protected User $officer;
    protected Member $member;
    protected LoanProduct $monthlyProduct;
    protected Area $area;
    protected Fund $fund;
    protected Loan $loan;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);

        $this->admin = User::where('email', 'admin@ekota.com')->first();
        $this->officer = User::officers()->first();
        $this->area = Area::first();

        $this->fund = Fund::where('code', 'WF')->orWhere('type', 'welfare')->first();

        // Get or create a monthly loan product
        $this->monthlyProduct = LoanProduct::where('frequency', 'monthly')->first() ?? LoanProduct::create([
            'code' => 'ML-TEST',
            'name' => 'Monthly Loan',
            'frequency' => 'monthly',
            'prefix' => 'ML',
            'interest_rate' => 10,
            'interest_type' => 'flat',
            'min_term' => 1,
            'max_term' => 12,
            'status' => 'active',
        ]);

        $this->member = Member::create([
            'member_no' => 'MB-FUND-01',
            'name' => 'Monthly Loan Member',
            'mobile' => '01711112222',
            'area_id' => $this->area->id,
            'field_officer_id' => $this->officer->id,
            'status' => 'active',
            'membership_date' => now()->toDateString(),
            'created_by' => $this->admin->id,
        ]);

        // Create disbursed monthly loan
        auth()->login($this->admin);

        $app = LoanApplication::create([
            'application_no' => 'APP-ML-01',
            'member_id' => $this->member->id,
            'loan_product_id' => $this->monthlyProduct->id,
            'requested_amount' => 12000,
            'requested_term' => 6,
            'area_id' => $this->area->id,
            'field_officer_id' => $this->officer->id,
            'application_date' => now()->toDateString(),
            'status' => 'approved',
            'approved_amount' => 12000,
            'approved_term' => 6,
            'approved_interest_rate' => 10,
            'created_by' => $this->admin->id,
        ]);

        $this->loan = app(LoanDisbursementService::class)->disburse($app, [
            'disbursement_date' => now()->toDateString(),
            'first_payment_date' => now()->addMonth()->toDateString(),
            'payment_method' => 'cash',
        ]);
    }

    public function test_monthly_loans_collection_page_displays_fund_collection_field_with_default_100(): void
    {
        $response = $this->actingAs($this->admin)->get(route('collection.loans.sheet', 'monthly'));

        $response->assertOk();
        $response->assertSee('Fund Collection');
        $response->assertSee('name="fund_amount"', false);
        $response->assertSee('value="100"', false);
    }

    public function test_monthly_loan_repayment_records_installment_and_fund_contribution(): void
    {
        $fundBalanceBefore = (float) $this->fund->refresh()->current_balance;
        $installmentAmount = 2200.00;
        $fundAmount = 100.00;
        $expectedGross = 2300.00;

        $response = $this->actingAs($this->admin)->post(route('collection.loans.store', 'monthly'), [
            'loan_id' => $this->loan->id,
            'amount' => $installmentAmount,
            'fund_amount' => $fundAmount,
            'collection_date' => now()->toDateString(),
            'payment_method' => 'cash',
            'notes' => 'Monthly installment with fund',
        ]);

        $response->assertSessionHasNoErrors();
        $this->loan->refresh();
        $this->fund->refresh();

        // 1. Loan repayment: total paid on loan is installment amount only
        $this->assertEquals($installmentAmount, (float) $this->loan->total_paid);

        // 2. Welfare Fund: balance increased by 100 Tk
        $this->assertEquals($fundBalanceBefore + 100.00, (float) $this->fund->current_balance);

        // 3. LoanTransaction record check
        $txn = LoanTransaction::where('loan_id', $this->loan->id)->latest('id')->first();
        $this->assertNotNull($txn);
        $this->assertEquals($installmentAmount, (float) $txn->amount);
        $this->assertEquals($expectedGross, (float) $txn->gross_amount);
        $this->assertEquals($fundAmount, (float) $txn->fund_amount);
        $this->assertNotNull($txn->fund_transaction_id);

        // 4. FundTransaction check
        $fundTxn = FundTransaction::find($txn->fund_transaction_id);
        $this->assertNotNull($fundTxn);
        $this->assertEquals(100.00, (float) $fundTxn->amount);
        $this->assertEquals('credit', $fundTxn->direction);
        $this->assertEquals('contribution', $fundTxn->type);
        $this->assertEquals($this->member->id, $fundTxn->member_id);
        $this->assertEquals($this->loan->id, $fundTxn->loan_id);
        $this->assertEquals($txn->id, $fundTxn->loan_transaction_id);

        // 5. Cash register check: received total gross cash (2300 Tk)
        $register = CashRegister::where('status', 'open')->first();
        $this->assertNotNull($register);
        $this->assertTrue((float) $register->total_in >= $expectedGross);
    }

    public function test_monthly_loan_repayment_auto_defaults_fund_to_100_when_not_specified(): void
    {
        $fundBalanceBefore = (float) $this->fund->refresh()->current_balance;

        $response = $this->actingAs($this->admin)->post(route('collection.loans.store', 'monthly'), [
            'loan_id' => $this->loan->id,
            'amount' => 2000,
            'collection_date' => now()->toDateString(),
            'payment_method' => 'cash',
        ]);

        $response->assertSessionHasNoErrors();
        $this->fund->refresh();

        // Automatically credited 100 Tk to Welfare Fund
        $this->assertEquals($fundBalanceBefore + 100.00, (float) $this->fund->current_balance);

        $txn = LoanTransaction::where('loan_id', $this->loan->id)->latest('id')->first();
        $this->assertEquals(100.00, (float) $txn->fund_amount);
        $this->assertEquals(2100.00, (float) $txn->gross_amount);
    }

    public function test_loan_receipt_displays_itemized_fund_breakdown(): void
    {
        $this->actingAs($this->admin)->post(route('collection.loans.store', 'monthly'), [
            'loan_id' => $this->loan->id,
            'amount' => 2200,
            'fund_amount' => 100,
            'collection_date' => now()->toDateString(),
            'payment_method' => 'cash',
        ]);

        $txn = LoanTransaction::where('loan_id', $this->loan->id)->latest('id')->first();

        $response = $this->actingAs($this->admin)->get(route('savings.receipts.show', [
            'type' => 'loan',
            'id' => $txn->id,
        ]));

        $response->assertOk();
        $response->assertSee('Total Paid');
        $response->assertSee('2,300.00');
        $response->assertSee('Loan Repayment');
        $response->assertSee('2,200.00');
        $response->assertSee('Welfare Fund');
        $response->assertSee('100.00');
    }

    public function test_deleting_monthly_loan_repayment_reverses_fund_contribution(): void
    {
        $this->actingAs($this->admin)->post(route('collection.loans.store', 'monthly'), [
            'loan_id' => $this->loan->id,
            'amount' => 2200,
            'fund_amount' => 100,
            'collection_date' => now()->toDateString(),
            'payment_method' => 'cash',
        ]);

        $txn = LoanTransaction::where('loan_id', $this->loan->id)->latest('id')->first();
        $fundTxn = FundTransaction::find($txn->fund_transaction_id);
        $fundBalanceAfterDeposit = (float) $this->fund->refresh()->current_balance;

        // Delete loan repayment
        $deleteResponse = $this->actingAs($this->admin)->post(route('collection.loans.transactions.destroy', $txn));
        $deleteResponse->assertSessionHasNoErrors();

        $this->fund->refresh();
        $this->assertEquals($fundBalanceAfterDeposit - 100.00, (float) $this->fund->current_balance);

        $fundTxn->refresh();
        $this->assertEquals('reversed', $fundTxn->status);
    }
}
