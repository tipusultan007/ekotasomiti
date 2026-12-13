<?php

namespace Database\Seeders;

use App\Models\Area;
use App\Models\AuditLog;
use App\Models\BankAccount;
use App\Models\BankTransaction;
use App\Models\CashRegister;
use App\Models\Expense;
use App\Models\ExpenseCategory;
use App\Models\FieldOfficerSettlement;
use App\Models\Fund;
use App\Models\FundTransaction;
use App\Models\Income;
use App\Models\IncomeCategory;
use App\Models\Loan;
use App\Models\LoanApplication;
use App\Models\LoanDocument;
use App\Models\LoanGuarantor;
use App\Models\LoanProduct;
use App\Models\Member;
use App\Models\MemberDocument;
use App\Models\MemberNominee;
use App\Models\SavingsAccount;
use App\Models\SavingsProgram;
use App\Models\SavingsWithdrawal;
use App\Models\User;
use App\Services\AccountNumberService;
use App\Services\CashSettlementService;
use App\Services\CashTransactionService;
use App\Services\FundService;
use App\Services\LoanDisbursementService;
use App\Services\LoanRepaymentService;
use App\Services\LoanScheduleService;
use App\Services\SavingsTransactionService;
use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Auth;

class DemoDataSeeder extends Seeder
{
    protected AccountNumberService $numbers;

    protected CashTransactionService $cash;

    protected SavingsTransactionService $savings;

    protected LoanDisbursementService $disburse;

    protected LoanRepaymentService $repay;

    protected CashSettlementService $settlements;

    protected FundService $funds;

    protected LoanScheduleService $schedules;

    public function run(): void
    {
        // 1. Ensure core defaults, roles, permissions, settings, and base products exist
        $this->call(DatabaseSeeder::class);

        $this->numbers = app(AccountNumberService::class);
        $this->cash = app(CashTransactionService::class);
        $this->savings = app(SavingsTransactionService::class);
        $this->disburse = app(LoanDisbursementService::class);
        $this->repay = app(LoanRepaymentService::class);
        $this->settlements = app(CashSettlementService::class);
        $this->funds = app(FundService::class);
        $this->schedules = app(LoanScheduleService::class);

        // 2. Seed administrative staff
        $manager = $this->seedUsers();
        Auth::login($manager);

        // 3. Seed operational areas & field officers
        $areas = Area::all()->keyBy('code');
        $officers = $this->seedOfficers($areas);

        // 4. Seed commercial bank accounts and realistic bank transactions
        $this->seedBankAccounts($manager);

        // 5. Seed cash register history, expenses, and other incomes
        $this->seedCashBook($manager);

        // 6. Seed real Bangladeshi members with nominees and documents
        $members = $this->seedMembers($officers, $areas);

        // 7. Seed savings accounts, historical deposits, and withdrawals
        $this->seedSavings($members, $officers, $areas);
        $this->seedWithdrawals($members, $officers, $manager);

        // 8. Seed specialized funds and member relief disbursements
        $this->seedFunds($manager, $members);

        // 9. Seed loans: daily, weekly, monthly, fixed interest, reducing balance, overdue, completed, written-off
        $this->seedLoans($members, $officers, $areas, $manager);

        // 10. Seed loan applications in pending, approved, and rejected states
        $this->seedLoanApplications($members, $officers, $manager);

        // 11. Seed daily field officer settlements (received and pending submission)
        $this->seedSettlements($officers, $manager);

        // Refresh overdue loan calculations for accurate metrics
        Loan::refreshOverdueStatus();

        $this->command->info('========================================================================');
        $this->command->info(' Ekota Somiti: Full Demo Data Seeded Successfully with Real Data!');
        $this->command->info('========================================================================');
        $this->command->info(' Demo Accounts (Password for all: password):');
        $this->command->info('  - Super Admin : admin@ekota.com');
        $this->command->info('  - Manager     : manager@ekota.com');
        $this->command->info('  - Cashier     : cashier@ekota.com');
        $this->command->info('  - Accountant  : accountant@ekota.com');
        $this->command->info('  - Field Staff : officer0@ekota.com ... officer4@ekota.com');
        $this->command->info('========================================================================');
    }

    protected function seedUsers(): User
    {
        $demoStaff = [
            ['name' => 'Tariqul Islam Chowdhury', 'email' => 'manager@ekota.com', 'role' => 'manager', 'phone' => '01711110001'],
            ['name' => 'Mohammad Nurul Huda', 'email' => 'cashier@ekota.com', 'role' => 'cashier', 'phone' => '01711110002'],
            ['name' => 'Kamrul Hasan Bhuiyan', 'email' => 'accountant@ekota.com', 'role' => 'accountant', 'phone' => '01711110003'],
        ];

        foreach ($demoStaff as $def) {
            $user = User::firstOrCreate(
                ['email' => $def['email']],
                [
                    'name' => $def['name'],
                    'phone' => $def['phone'],
                    'password' => 'password',
                    'is_active' => true,
                    'last_login_at' => now()->subHours(2),
                ]
            );
            $user->syncRoles([$def['role']]);
        }

        return User::where('email', 'manager@ekota.com')->first();
    }

    protected function seedOfficers($areas): array
    {
        $officerDefs = [
            ['code' => 'FO-01', 'name' => 'Rahim Uddin Patwary', 'mobile' => '01810000001', 'area' => 'CTG-01'],
            ['code' => 'FO-02', 'name' => 'Karim Miah Sikder', 'mobile' => '01810000002', 'area' => 'CTG-01'],
            ['code' => 'FO-03', 'name' => 'Hasina Begum', 'mobile' => '01810000003', 'area' => 'CTG-02'],
            ['code' => 'FO-04', 'name' => 'Jamal Hossain Babul', 'mobile' => '01810000004', 'area' => 'CTG-02'],
            ['code' => 'FO-05', 'name' => 'Nasrin Akter Sumi', 'mobile' => '01810000005', 'area' => 'CTG-03'],
        ];

        $officers = [];

        foreach ($officerDefs as $i => $def) {
            $user = User::firstOrCreate(
                ['email' => "officer{$i}@ekota.com"],
                [
                    'name' => $def['name'],
                    'phone' => $def['mobile'],
                    'password' => 'password',
                    'is_active' => true,
                    'last_login_at' => now()->subMinutes(30),
                ]
            );
            $user->syncRoles(['field_officer']);

            if (isset($areas[$def['area']])) {
                $user->areas()->syncWithoutDetaching([$areas[$def['area']]->id]);
            }

            $officers[] = $user;
        }

        return $officers;
    }

    protected function seedBankAccounts(User $manager): void
    {
        $accounts = [
            [
                'account_number' => '120340008912',
                'account_name' => 'Ekota Somiti Main Operating Account',
                'bank_name' => 'Sonali Bank PLC',
                'branch' => 'Agrabad Corporate Branch, Chattogram',
                'opening_balance' => 300000,
                'current_balance' => 270000,
                'status' => 'active',
                'transactions' => [
                    ['type' => 'deposit', 'direction' => 'in', 'amount' => 50000, 'days_ago' => 5, 'ref' => 'DEP-SON-8910', 'notes' => 'Surplus cash collection deposit from branch vault'],
                    ['type' => 'withdrawal', 'direction' => 'out', 'amount' => 80000, 'days_ago' => 2, 'ref' => 'CHQ-481920', 'notes' => 'Cash withdrawal for office vault micro-loan disbursements'],
                ],
            ],
            [
                'account_number' => '20501890200145',
                'account_name' => 'Ekota Somiti Collection & Reserve Account',
                'bank_name' => 'Islami Bank Bangladesh PLC',
                'branch' => 'Halishahar Branch, Chattogram',
                'opening_balance' => 200000,
                'current_balance' => 204000,
                'status' => 'active',
                'transactions' => [
                    ['type' => 'transfer', 'direction' => 'in', 'amount' => 40000, 'days_ago' => 4, 'ref' => 'BEFTN-20261014', 'notes' => 'Inter-bank fund transfer from Sonali Bank for operational liquidity'],
                    ['type' => 'withdrawal', 'direction' => 'out', 'amount' => 36000, 'days_ago' => 1, 'ref' => 'CHQ-IBBL-901', 'notes' => 'Quarterly office advance and staff insurance premium payment'],
                ],
            ],
            [
                'account_number' => '15012048923001',
                'account_name' => 'Ekota Somiti Microfinance Revolving Fund',
                'bank_name' => 'BRAC Bank PLC',
                'branch' => 'New Market Branch, Chattogram',
                'opening_balance' => 150000,
                'current_balance' => 175000,
                'status' => 'active',
                'transactions' => [
                    ['type' => 'deposit', 'direction' => 'in', 'amount' => 25000, 'days_ago' => 0, 'ref' => 'DEP-BRAC-01', 'notes' => 'Weekly center collection deposit from Field Officer FO-05'],
                ],
            ],
        ];

        foreach ($accounts as $def) {
            $bankAccount = BankAccount::firstOrCreate(
                ['account_number' => $def['account_number']],
                [
                    'account_name' => $def['account_name'],
                    'bank_name' => $def['bank_name'],
                    'branch' => $def['branch'],
                    'opening_balance' => $def['opening_balance'],
                    'current_balance' => $def['current_balance'],
                    'status' => $def['status'],
                ]
            );

            if ($bankAccount->wasRecentlyCreated) {
                foreach ($def['transactions'] as $t) {
                    $date = now()->subDays($t['days_ago'])->toDateString();
                    $txnNo = $this->numbers->nextTransactionNumber('bank_txn', 'BT-', true, $date);

                    BankTransaction::create([
                        'txn_no' => $txnNo,
                        'bank_account_id' => $bankAccount->id,
                        'type' => $t['type'],
                        'direction' => $t['direction'],
                        'amount' => $t['amount'],
                        'txn_date' => $date,
                        'reference' => $t['ref'],
                        'notes' => $t['notes'],
                        'created_by' => $manager->id,
                    ]);
                }
            }
        }
    }

    protected function seedCashBook(User $manager): void
    {
        // 1. Ensure realistic historical cash register for continuity
        $yesterday = now()->subDay()->toDateString();
        CashRegister::firstOrCreate(
            ['register_date' => $yesterday],
            [
                'opening_balance' => 120000,
                'total_in' => 52000,
                'total_out' => 22000,
                'closing_balance' => 150000,
                'opened_by' => $manager->id,
                'opened_at' => now()->subDay()->setTime(8, 45),
                'closed_by' => $manager->id,
                'closed_at' => now()->subDay()->setTime(17, 30),
                'status' => 'closed',
            ]
        );

        // 2. Open today's register with opening balance carried forward
        $today = now()->toDateString();
        $todayRegister = CashRegister::firstOrCreate(
            ['register_date' => $today],
            [
                'opening_balance' => 150000,
                'total_in' => 0,
                'total_out' => 0,
                'opened_by' => $manager->id,
                'opened_at' => now()->setTime(8, 50),
                'status' => 'open',
            ]
        );

        if ($todayRegister->opening_balance <= 0) {
            $todayRegister->update(['opening_balance' => 150000]);
        }

        // 3. Seed Expense Categories & Realistic Expenses
        $expenseCategories = [
            'Office Rent', 'Utilities & Electricity', 'Passbook & Stationery Printing',
            'Staff Conveyance & Fuel', 'Office Entertainment & Refreshment', 'Cleaning & Sanitation',
        ];
        $expenseCatIds = [];
        foreach ($expenseCategories as $name) {
            $expenseCatIds[$name] = ExpenseCategory::firstOrCreate(['name' => $name], ['status' => 'active'])->id;
        }

        $expenses = [
            ['category' => 'Office Rent', 'amount' => 12000, 'days_ago' => 1, 'payee' => 'M. A. Jalil Chowdhury', 'desc' => 'Monthly branch office rent for Halishahar premises'],
            ['category' => 'Utilities & Electricity', 'amount' => 2450, 'days_ago' => 2, 'payee' => 'BPDB Chattogram', 'desc' => 'Office electricity bill payment for current month'],
            ['category' => 'Passbook & Stationery Printing', 'amount' => 3500, 'days_ago' => 3, 'payee' => 'City Offset Press, New Market', 'desc' => 'Printing 500 pcs member passbooks and collection sheets'],
            ['category' => 'Staff Conveyance & Fuel', 'amount' => 1800, 'days_ago' => 0, 'payee' => 'Field Operations Team', 'desc' => 'Weekly motorcycle fuel & travel conveyance for field officers'],
            ['category' => 'Office Entertainment & Refreshment', 'amount' => 950, 'days_ago' => 0, 'payee' => 'Bismillah Tea Stall', 'desc' => 'Tea, snacks & refreshments for weekly center meeting'],
            ['category' => 'Cleaning & Sanitation', 'amount' => 700, 'days_ago' => 4, 'payee' => 'Clean & Care Services', 'desc' => 'Monthly office hygiene supplies and cleaning service'],
        ];

        foreach ($expenses as $def) {
            $date = now()->subDays($def['days_ago']);
            $no = $this->numbers->nextTransactionNumber('expense', 'EXP-', true, $date->toDateString());

            $expense = Expense::firstOrCreate(
                ['expense_date' => $date->toDateString(), 'expense_category_id' => $expenseCatIds[$def['category']], 'amount' => $def['amount']],
                [
                    'expense_no' => $no,
                    'payment_method' => 'cash',
                    'payee' => $def['payee'],
                    'description' => $def['desc'],
                    'created_by' => $manager->id,
                    'status' => 'posted',
                ]
            );

            if ($expense->wasRecentlyCreated) {
                $reg = $this->cash->openRegister($date->toDateString());
                $this->cash->record(
                    register: $reg,
                    type: 'expense',
                    direction: 'out',
                    amount: (float) $def['amount'],
                    source: $expense,
                    paymentMethod: 'cash',
                    reference: $no,
                    notes: $def['category'] . ' - ' . $def['payee'],
                );
            }
        }

        // 4. Seed Income Categories & Realistic Incomes
        $incomeCategories = [
            'Membership Admission Fee', 'Loan Processing Fee', 'Passbook Replacement Fee', 'Bank SND Account Profit',
        ];
        $incomeCatIds = [];
        foreach ($incomeCategories as $name) {
            $incomeCatIds[$name] = IncomeCategory::firstOrCreate(['name' => $name], ['status' => 'active'])->id;
        }

        $incomes = [
            ['category' => 'Membership Admission Fee', 'amount' => 2500, 'days_ago' => 1, 'source' => 'New Member Admissions', 'desc' => 'Admission and registration fees collected from 25 new members'],
            ['category' => 'Loan Processing Fee', 'amount' => 3400, 'days_ago' => 2, 'source' => 'Borrower Applications', 'desc' => 'Form and documentation processing fees from approved loan applicants'],
            ['category' => 'Passbook Replacement Fee', 'amount' => 400, 'days_ago' => 0, 'source' => 'Passbook Re-issuance', 'desc' => 'Fees collected for re-issuing 4 damaged or lost savings passbooks'],
            ['category' => 'Bank SND Account Profit', 'amount' => 1850, 'days_ago' => 4, 'source' => 'Sonali Bank SND Return', 'desc' => 'Monthly interest credited from liquid operational savings balance'],
        ];

        foreach ($incomes as $def) {
            $date = now()->subDays($def['days_ago']);
            $no = $this->numbers->nextTransactionNumber('income', 'INC-', true, $date->toDateString());

            $income = Income::firstOrCreate(
                ['income_date' => $date->toDateString(), 'income_category_id' => $incomeCatIds[$def['category']], 'amount' => $def['amount']],
                [
                    'income_no' => $no,
                    'payment_method' => 'cash',
                    'source' => $def['source'],
                    'description' => $def['desc'],
                    'created_by' => $manager->id,
                    'status' => 'posted',
                ]
            );

            if ($income->wasRecentlyCreated) {
                $reg = $this->cash->openRegister($date->toDateString());
                $this->cash->record(
                    register: $reg,
                    type: 'other_income',
                    direction: 'in',
                    amount: (float) $def['amount'],
                    source: $income,
                    paymentMethod: 'cash',
                    reference: $no,
                    notes: $def['category'] . ' - ' . $def['source'],
                );
            }
        }
    }

    protected function seedMembers(array $officers, $areas): array
    {
        $memberProfiles = [
            [
                'name' => 'Md. Rafiqul Islam',
                'name_bn' => 'মোঃ রফিকুল ইসলাম',
                'father' => 'Md. Siraj Miah',
                'mother' => 'Amena Begum',
                'gender' => 'male',
                'occupation' => 'Shopkeeper / মুদি ব্যবসায়ী',
                'address' => 'House 14, Road 3, Block-B, Halishahar H/A, Chattogram',
                'nominee_name' => 'Md. Tariqul Islam',
                'nominee_rel' => 'Son',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Fatema Begum',
                'name_bn' => 'ফাতেমা বেগম',
                'father' => 'Late Abdur Rahim',
                'mother' => 'Zulekha Khatun',
                'gender' => 'female',
                'occupation' => 'Tailor & Boutique / দর্জি উদ্যোক্তা',
                'address' => 'Lane 5, Barapool, Halishahar, Chattogram',
                'nominee_name' => 'Md. Delwar Hossain',
                'nominee_rel' => 'Husband',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Md. Jahangir Alam',
                'name_bn' => 'মোঃ জাহাঙ্গীর আলম',
                'father' => 'Haji Abdul Gafur',
                'mother' => 'Fatema Bibi',
                'gender' => 'male',
                'occupation' => 'Vegetable Wholesaler / কাঁচামাল আড়তদার',
                'address' => 'Badamtoli Mor, Agrabad C/A, Chattogram',
                'nominee_name' => 'Maksuda Begum',
                'nominee_rel' => 'Wife',
                'area_code' => 'CTG-02',
            ],
            [
                'name' => 'Rokeya Sultana',
                'name_bn' => 'রোকেয়া সুলতানা',
                'father' => 'Md. Mostafa Kamal',
                'mother' => 'Rokeya Begum',
                'gender' => 'female',
                'occupation' => 'Poultry Farmer / পোল্ট্রি খামারি',
                'address' => 'CDA Residential Area, Agrabad, Chattogram',
                'nominee_name' => 'Md. Kamal Hossain',
                'nominee_rel' => 'Brother',
                'area_code' => 'CTG-02',
            ],
            [
                'name' => 'Md. Sirajul Islam',
                'name_bn' => 'মোঃ সিরাজুল ইসলাম',
                'father' => 'Md. Mokbul Ahmed',
                'mother' => 'Halima Khatun',
                'gender' => 'male',
                'occupation' => 'Rickshaw Garage Owner / রিকশা গ্যারেজ মালিক',
                'address' => 'Katasur Lane, Halishahar, Chattogram',
                'nominee_name' => 'Sumaiya Akter',
                'nominee_rel' => 'Daughter',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Shirin Akter',
                'name_bn' => 'শিরিন আক্তার',
                'father' => 'Nurul Huda',
                'mother' => 'Rezia Begum',
                'gender' => 'female',
                'occupation' => 'Handicrafts Artisan / হস্তশিল্প কারিগর',
                'address' => 'Station Road, Reazuddin Bazar, New Market, Chattogram',
                'nominee_name' => 'Hosne Ara Begum',
                'nominee_rel' => 'Sister',
                'area_code' => 'CTG-03',
            ],
            [
                'name' => 'Md. Shahjahan Mia',
                'name_bn' => 'মোঃ শাহজাহান মিয়া',
                'father' => 'Late Abdul Kader',
                'mother' => 'Morium Nessa',
                'gender' => 'male',
                'occupation' => 'Hardware Merchant / হার্ডওয়্যার ব্যবসায়ী',
                'address' => 'Commerce College Road, Agrabad, Chattogram',
                'nominee_name' => 'Md. Abdul Motaleb',
                'nominee_rel' => 'Son',
                'area_code' => 'CTG-02',
            ],
            [
                'name' => 'Farzana Akter',
                'name_bn' => 'ফারজানা আক্তার',
                'father' => 'Md. Ali Akbar',
                'mother' => 'Shahanara Begum',
                'gender' => 'female',
                'occupation' => 'Catering & Food Service / খাবার সরবরাহকারী',
                'address' => 'Block-L, Halishahar Housing Estate, Chattogram',
                'nominee_name' => 'Md. Harun Ur Rashid',
                'nominee_rel' => 'Husband',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Md. Kamal Hossain',
                'name_bn' => 'মোঃ কামাল হোসেন',
                'father' => 'Md. Nurul Islam',
                'mother' => 'Kulsum Bibi',
                'gender' => 'male',
                'occupation' => 'Fruit Retailer / ফল ব্যবসায়ী',
                'address' => 'Jubilee Road, New Market, Chattogram',
                'nominee_name' => 'Kulsum Bibi',
                'nominee_rel' => 'Mother',
                'area_code' => 'CTG-03',
            ],
            [
                'name' => 'Nasima Begum',
                'name_bn' => 'নাসিমা বেগম',
                'father' => 'Md. Joynal Abedin',
                'mother' => 'Anwara Begum',
                'gender' => 'female',
                'occupation' => 'Embroidery Worker / নকশিকাঁথা কারিগর',
                'address' => 'Rampura, Halishahar, Chattogram',
                'nominee_name' => 'Md. Shakil',
                'nominee_rel' => 'Son',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Md. Delwar Hossain',
                'name_bn' => 'মোঃ দেলোয়ার হোসেন',
                'father' => 'Md. Monirul Haque',
                'mother' => 'Hasna Hena',
                'gender' => 'male',
                'occupation' => 'Auto Mechanic / অটোমোবাইল মেকানিক',
                'address' => 'Strand Road, Agrabad, Chattogram',
                'nominee_name' => 'Rasheda Begum',
                'nominee_rel' => 'Wife',
                'area_code' => 'CTG-02',
            ],
            [
                'name' => 'Salma Khatun',
                'name_bn' => 'সালমা খাতুন',
                'father' => 'Md. Younus Ali',
                'mother' => 'Momtaz Begum',
                'gender' => 'female',
                'occupation' => 'Dairy Farming / দুগ্ধ খামারি',
                'address' => 'Station Colony, New Market, Chattogram',
                'nominee_name' => 'Md. Anwar Hossain',
                'nominee_rel' => 'Husband',
                'area_code' => 'CTG-03',
            ],
            [
                'name' => 'Md. Harun Ur Rashid',
                'name_bn' => 'মোঃ হারুন উর রশিদ',
                'father' => 'Late Abul Bashar',
                'mother' => 'Suraiya Begum',
                'gender' => 'male',
                'occupation' => 'Electronics Technician / ইলেক্ট্রনিক্স টেকনিশিয়ান',
                'address' => 'Block-G, Halishahar, Chattogram',
                'nominee_name' => 'Morium Begum',
                'nominee_rel' => 'Wife',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Morium Begum',
                'name_bn' => 'মরিয়ম বেগম',
                'father' => 'Md. Shamsul Huda',
                'mother' => 'Ayesha Siddika',
                'gender' => 'female',
                'occupation' => 'Handloom Weaver / তাঁত কারিগর',
                'address' => 'Chowdhury Para, Halishahar, Chattogram',
                'nominee_name' => 'Md. Sohel Rana',
                'nominee_rel' => 'Son',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Md. Nurul Absar',
                'name_bn' => 'মোঃ নুরুল আবছার',
                'father' => 'Haji Sultan Ahmed',
                'mother' => 'Khatun Jannat',
                'gender' => 'male',
                'occupation' => 'Fish Trader / মৎস্য ব্যবসায়ী',
                'address' => 'Choto Pool, Agrabad, Chattogram',
                'nominee_name' => 'Jesmin Ara',
                'nominee_rel' => 'Wife',
                'area_code' => 'CTG-02',
            ],
            [
                'name' => 'Taslima Nasrin',
                'name_bn' => 'তাসলিমা নাসরিন',
                'father' => 'Md. Zakir Hossain',
                'mother' => 'Dilruba Begum',
                'gender' => 'female',
                'occupation' => 'Beauty Parlor Owner / বিউটিশিয়ান',
                'address' => 'Anderkilla Road, New Market, Chattogram',
                'nominee_name' => 'Md. Mizanur Rahman',
                'nominee_rel' => 'Brother',
                'area_code' => 'CTG-03',
            ],
            [
                'name' => 'Md. Mizanur Rahman',
                'name_bn' => 'মোঃ মিজানুর রহমান',
                'father' => 'Md. Abdul Mannan',
                'mother' => 'Rabeya Khatun',
                'gender' => 'male',
                'occupation' => 'CNG Auto Driver / সিএনজি অটোরিকশা চালক',
                'address' => 'Access Road, Agrabad, Chattogram',
                'nominee_name' => 'Shahida Parvin',
                'nominee_rel' => 'Wife',
                'area_code' => 'CTG-02',
            ],
            [
                'name' => 'Shahida Parvin',
                'name_bn' => 'শাহিদা পারভীন',
                'father' => 'Md. Shah Alam',
                'mother' => 'Nurjahan Begum',
                'gender' => 'female',
                'occupation' => 'Garment Quality Inspector / পোশাক কর্মী',
                'address' => 'Block-A, Halishahar H/A, Chattogram',
                'nominee_name' => 'Md. Rubel Hossain',
                'nominee_rel' => 'Husband',
                'area_code' => 'CTG-01',
            ],
            [
                'name' => 'Md. Abdul Motaleb',
                'name_bn' => 'মোঃ আব্দুল মোতালেব',
                'father' => 'Late Kashem Ali',
                'mother' => 'Amena Khatun',
                'gender' => 'male',
                'occupation' => 'Tea & Snacks Stall / চা বিক্রেতা',
                'address' => 'Railway Station Mor, New Market, Chattogram',
                'nominee_name' => 'Salma Parvin',
                'nominee_rel' => 'Daughter',
                'area_code' => 'CTG-03',
            ],
            [
                'name' => 'Rehana Akter',
                'name_bn' => 'রেহানা আক্তার',
                'father' => 'Md. Habibur Rahman',
                'mother' => 'Shamsun Nahar',
                'gender' => 'female',
                'occupation' => 'Cottage Food Maker / পিঠা ও নাস্তা প্রস্তুতকারক',
                'address' => 'Muhuri Para, Agrabad, Chattogram',
                'nominee_name' => 'Md. Al Amin',
                'nominee_rel' => 'Brother',
                'area_code' => 'CTG-02',
            ],
        ];

        $members = [];

        foreach ($memberProfiles as $i => $def) {
            $mobile = '018' . str_pad((string) (1234501 + $i), 8, '0', STR_PAD_LEFT);
            $nid = (string) (19800000000000000 + ($i * 123456) + 101);
            $area = $areas[$def['area_code']] ?? $areas->first();

            // Find officer assigned to this area
            $officer = collect($officers)->first(function ($off) use ($area) {
                return $off->areas->contains('id', $area->id);
            }) ?? $officers[$i % count($officers)];

            $member = Member::firstOrCreate(
                ['mobile' => $mobile],
                [
                    'membership_date' => now()->subMonths(8)->subDays($i * 4),
                    'name' => $def['name'],
                    'name_bn' => $def['name_bn'],
                    'father_husband_name' => $def['father'],
                    'mother_name' => $def['mother'],
                    'dob' => now()->subYears(26 + ($i % 22))->subMonths($i % 11)->toDateString(),
                    'gender' => $def['gender'],
                    'nid' => $nid,
                    'address' => $def['address'],
                    'area_id' => $area->id,
                    'field_officer_id' => $officer->id,
                    'occupation' => $def['occupation'],
                    'status' => 'active',
                    'created_by' => $officer->id,
                ]
            );

            // Seed Nominee
            MemberNominee::firstOrCreate(
                ['member_id' => $member->id, 'name' => $def['nominee_name']],
                [
                    'relationship' => $def['nominee_rel'],
                    'nid' => (string) (19900000000000000 + ($i * 654321) + 202),
                    'mobile' => '017' . str_pad((string) (7654301 + $i), 8, '0', STR_PAD_LEFT),
                    'address' => $def['address'],
                    'percentage' => 100,
                    'priority' => 1,
                ]
            );

            // Seed Sample Member Documents
            if ($member->wasRecentlyCreated && $i < 6) {
                MemberDocument::firstOrCreate(
                    ['member_id' => $member->id, 'type' => 'nid'],
                    [
                        'title' => 'National ID Card (Smart Card)',
                        'file_path' => 'demo/member_nid.pdf',
                        'notes' => 'Verified with original biometric NID',
                    ]
                );
                MemberDocument::firstOrCreate(
                    ['member_id' => $member->id, 'type' => 'utility_bill'],
                    [
                        'title' => 'Electricity Utility Bill Copy',
                        'file_path' => 'demo/utility_bill.pdf',
                        'notes' => 'Address verified by Field Officer',
                    ]
                );
            }

            $members[] = $member;
        }

        return $members;
    }

    protected function seedSavings(array $members, array $officers, $areas): void
    {
        $programs = SavingsProgram::all()->keyBy('code');

        foreach ($members as $i => $member) {
            $officer = $member->fieldOfficer ?? $officers[$i % count($officers)];

            // Every member opens Daily Savings
            if (isset($programs['DS'])) {
                $daily = $this->openSavingsAccount($member, $programs['DS'], $officer);
                $this->postSavingsDeposits($daily, 'daily', 15);
            }

            // Every 2nd member opens Weekly Savings
            if ($i % 2 === 0 && isset($programs['WS'])) {
                $weekly = $this->openSavingsAccount($member, $programs['WS'], $officer);
                $this->postSavingsDeposits($weekly, 'weekly', 8);
            }

            // Every 3rd member opens Monthly Savings (which contributes ৳50 to Welfare Fund)
            if ($i % 3 === 0 && isset($programs['MS'])) {
                $monthly = $this->openSavingsAccount($member, $programs['MS'], $officer);
                $this->postSavingsDeposits($monthly, 'monthly', 4);
            }
        }
    }

    /**
     * The member's account in their area (opened on first use). For a loan, an
     * account that already has an active loan is skipped and a new one opened.
     */
    protected function memberAccountId(Member $member, bool $forLoan = false): int
    {
        $service = app(\App\Services\AccountService::class);

        foreach ($member->accounts()->active()->where('area_id', $member->area_id)->orderBy('account_no')->get() as $account) {
            if (! $forLoan) {
                return $account->id;
            }
            try {
                $service->assertCanAddLoan($account);

                return $account->id;
            } catch (\Illuminate\Validation\ValidationException) {
                // busy: try the next account
            }
        }

        return $service->open($member, $member->area_id)->id;
    }

    protected function openSavingsAccount(Member $member, SavingsProgram $program, User $officer): SavingsAccount
    {
        $openingDate = match ($program->frequency) {
            'daily' => now()->subDays(25),
            'weekly' => now()->subDays(45),
            default => now()->subDays(120),
        };

        $account = SavingsAccount::firstOrCreate(
            ['member_id' => $member->id, 'savings_program_id' => $program->id],
            [
                'account_id' => $this->memberAccountId($member),
                'area_id' => $member->area_id,
                'field_officer_id' => $officer->id,
                'opening_date' => $openingDate,
                'opening_balance' => 0,
                'current_balance' => 0,
                'min_deposit' => $program->min_deposit,
                'expected_deposit' => $program->expected_deposit,
                'status' => 'active',
                'created_by' => $officer->id,
            ]
        );

        if (! $account->transactions()->where('type', 'account_opening')->exists()) {
            $this->savings->accountOpening($account, $this->depositPayload($program->expected_deposit, $openingDate, $officer, 'Account opening initial deposit'));
        }

        return $account;
    }

    protected function postSavingsDeposits(SavingsAccount $account, string $frequency, int $count): void
    {
        if ($account->transactions()->where('type', 'deposit')->count() >= $count) {
            return;
        }

        $dates = $this->collectionDates($frequency, $count);
        $amount = (float) $account->expected_deposit;
        $officer = $account->fieldOfficer ?? User::role('field_officer')->first();

        foreach ($dates as $date) {
            $this->savings->deposit($account, $this->depositPayload($amount, $date, $officer, "Regular {$frequency} deposit"));
        }
    }

    protected function depositPayload(float $amount, Carbon $date, User $officer, string $notes = 'Savings deposit'): array
    {
        return [
            'amount' => $amount,
            'txn_date' => $date->toDateString(),
            'collection_date' => $date->toDateString(),
            'payment_method' => 'cash',
            'field_officer_id' => $officer->id,
            'area_id' => $officer->areas()->first()?->id ?? Area::first()->id,
            'notes' => $notes,
        ];
    }

    protected function collectionDates(string $frequency, int $count): array
    {
        $dates = [];
        $cursor = now()->startOfDay();

        while (count($dates) < $count) {
            if ($frequency === 'monthly') {
                $dates[] = $cursor->copy();
                $cursor = $cursor->subMonths(1);
                continue;
            }

            if ($frequency === 'weekly') {
                $dates[] = $cursor->copy();
                $cursor = $cursor->subDays(7);
                continue;
            }

            // Exclude Friday (weekly somiti holiday in BD)
            if ($cursor->dayOfWeek !== Carbon::FRIDAY) {
                $dates[] = $cursor->copy();
            }
            $cursor = $cursor->subDay();
        }

        return $dates;
    }

    protected function seedWithdrawals(array $members, array $officers, User $manager): void
    {
        // 1. Withdrawal on Daily Savings Account: withdraw ৳500 safely
        $dailyAccount = $members[0]->savingsAccounts()->whereHas('program', fn ($q) => $q->where('code', 'DS'))->first();
        if ($dailyAccount) {
            $dailyAccount->refresh();
            if ($dailyAccount->current_balance >= 500 && ! $dailyAccount->transactions()->where('type', 'withdrawal')->exists()) {
                $this->makeWithdrawal($dailyAccount, 500, 'Member child medical expense payout');
            }
        }

        // 2. Withdrawal on Weekly Savings Account: withdraw ৳1,000 safely
        $weeklyAccount = $members[4]->savingsAccounts()->whereHas('program', fn ($q) => $q->where('code', 'WS'))->first();
        if ($weeklyAccount) {
            $weeklyAccount->refresh();
            if ($weeklyAccount->current_balance >= 1000 && ! $weeklyAccount->transactions()->where('type', 'withdrawal')->exists()) {
                $this->makeWithdrawal($weeklyAccount, 1000, 'Household emergency repair payout');
            }
        }

        // 3. Withdrawal on Weekly Savings Account 2: withdraw ৳1,000 safely
        $weeklyAccount2 = $members[2]->savingsAccounts()->whereHas('program', fn ($q) => $q->where('code', 'WS'))->first();
        if ($weeklyAccount2) {
            $weeklyAccount2->refresh();
            if ($weeklyAccount2->current_balance >= 1000 && ! $weeklyAccount2->transactions()->where('type', 'withdrawal')->exists()) {
                $this->makeWithdrawal($weeklyAccount2, 1000, 'Family festival expense');
            }
        }

        // 4. Seed a pending withdrawal request for testing approval workflow
        $targetAccount = $members[6]->savingsAccounts()->first();
        if ($targetAccount && ! SavingsWithdrawal::where('savings_account_id', $targetAccount->id)->exists()) {
            SavingsWithdrawal::create([
                'request_no' => $this->numbers->nextTransactionNumber('savings_withdrawal', 'SWR-', true),
                'savings_account_id' => $targetAccount->id,
                'member_id' => $targetAccount->member_id,
                'requested_amount' => 1500,
                'purpose' => 'Urgent family illness hospital fee assistance',
                'requested_by' => $targetAccount->field_officer_id ?? $officers[0]->id,
                'requested_at' => now()->subHours(3),
                'status' => 'pending',
                'remarks' => 'Applicant submitted hospital doctor prescription copy.',
            ]);
        }
    }

    protected function makeWithdrawal(SavingsAccount $account, float $amount, string $notes = 'Savings withdrawal'): void
    {
        $this->savings->withdraw($account, [
            'amount' => $amount,
            'txn_date' => now()->subDay()->toDateString(),
            'collection_date' => now()->subDay()->toDateString(),
            'payment_method' => 'cash',
            'field_officer_id' => $account->field_officer_id,
            'area_id' => $account->area_id,
            'notes' => $notes,
        ]);
    }

    protected function seedFunds(User $manager, array $members): void
    {
        $welfareFund = Fund::where('code', 'WF')->first();
        $disasterFund = Fund::where('code', 'DRF')->first();
        $educationFund = Fund::where('code', 'ETF')->first();

        // 1. Direct initial capital contributions to funds if balance is zero
        if ($disasterFund && $disasterFund->current_balance <= 0) {
            $this->funds->recordContribution($disasterFund, 100000, [
                'txn_date' => now()->subDays(60)->toDateString(),
                'payment_method' => 'bank',
                'reference' => 'GRANT-DRF-2026',
                'notes' => 'Institutional allocation for disaster relief fund reserve',
                'record_cash' => false,
            ]);
        }

        if ($educationFund && $educationFund->current_balance <= 0) {
            $this->funds->recordContribution($educationFund, 50000, [
                'txn_date' => now()->subDays(60)->toDateString(),
                'payment_method' => 'bank',
                'reference' => 'DONATION-ETF-01',
                'notes' => 'Annual CSR grant for member children educational support',
                'record_cash' => false,
            ]);
        }

        // 2. Member welfare disbursements (grants paid out to members)
        if ($welfareFund && $welfareFund->current_balance >= 5000) {
            if (! FundTransaction::where('fund_id', $welfareFund->id)->where('type', 'disbursement')->exists()) {
                $this->funds->recordDisbursement($welfareFund, 5000, [
                    'member_id' => $members[1]->id, // Fatema Begum
                    'amount' => 5000,
                    'txn_date' => now()->subDays(10)->toDateString(),
                    'payment_method' => 'cash',
                    'reference' => 'MED-WF-001',
                    'notes' => 'Emergency medical aid grant for member daughter surgery',
                ]);
            }
        }

        if ($disasterFund && $disasterFund->current_balance >= 4000) {
            if (! FundTransaction::where('fund_id', $disasterFund->id)->where('type', 'disbursement')->exists()) {
                $this->funds->recordDisbursement($disasterFund, 4000, [
                    'member_id' => $members[0]->id, // Md. Rafiqul Islam
                    'amount' => 4000,
                    'txn_date' => now()->subDays(7)->toDateString(),
                    'payment_method' => 'cash',
                    'reference' => 'FLOOD-REL-01',
                    'notes' => 'Emergency grant for shop inventory water damage during tidal flood',
                ]);
            }
        }

        if ($educationFund && $educationFund->current_balance >= 3000) {
            if (! FundTransaction::where('fund_id', $educationFund->id)->where('type', 'disbursement')->exists()) {
                $this->funds->recordDisbursement($educationFund, 3000, [
                    'member_id' => $members[4]->id, // Md. Sirajul Islam
                    'amount' => 3000,
                    'txn_date' => now()->subDays(4)->toDateString(),
                    'payment_method' => 'cash',
                    'reference' => 'SCHOLAR-2026',
                    'notes' => 'Merit scholarship grant for daughter passing SSC with distinction',
                ]);
            }
        }
    }

    protected function seedLoans(array $members, array $officers, $areas, User $manager): void
    {
        $products = LoanProduct::all()->keyBy('code');

        // 1. Daily Loan: Active in good standing (60 days, 10% flat, 30 paid)
        $loan1 = $this->createLoan(
            $members[0], $products['DL'], $officers[0],
            20000, 60, 10, now()->subDays(30), now()->subDays(30),
            collect(range(1, 30)), 'percentage', null, 'Daily grocery shop cash flow rotation'
        );
        $this->addGuarantorAndDocs($loan1, 'Md. Nurul Absar', 'Brother', '01811234515', 'Halishahar, Chattogram');

        // 2. Weekly Loan: Active in good standing with Welfare Fund contributions (26 weeks, 20% flat, 10 paid)
        $loan2 = $this->createLoan(
            $members[1], $products['WL'], $officers[1],
            50000, 26, 20, now()->subWeeks(10), now()->subWeeks(10),
            collect(range(1, 10)), 'percentage', null, 'Boutique clothing materials bulk purchase', 20.0
        );
        $this->addGuarantorAndDocs($loan2, 'Md. Delwar Hossain', 'Husband', '01811234511', 'Halishahar, Chattogram');

        // 3. Monthly Loan: Active in good standing (12 months, 20% flat, 4 paid)
        $loan3 = $this->createLoan(
            $members[2], $products['ML'], $officers[2],
            100000, 12, 20, now()->subMonths(4), now()->subMonths(4),
            collect(range(1, 4)), 'percentage', null, 'Vegetable wholesale warehouse expansion', 50.0
        );
        $this->addGuarantorAndDocs($loan3, 'Md. Jahangir Alam', 'Partner', '01811234503', 'Agrabad, Chattogram');

        // 4. Monthly Loan: Fully Repaid / Completed Loan (6 months, 20% flat, all 6 paid in full)
        $loan4 = $this->createLoan(
            $members[3], $products['ML'], $officers[3],
            60000, 6, 20, now()->subMonths(6), now()->subMonths(6),
            collect(range(1, 6)), 'percentage', null, 'Poultry farm feed and sheds renovation'
        );
        $this->addGuarantorAndDocs($loan4, 'Md. Kamal Hossain', 'Brother', '01811234509', 'Agrabad, Chattogram');

        // 5. Weekly Loan: Overdue / Delinquent Loan (20 weeks, 20% flat, only 1 partial payment made 6 weeks ago)
        $overdueLoan = $this->createLoan(
            $members[4], $products['WL'], $officers[0],
            30000, 20, 20, now()->subWeeks(7), now()->subWeeks(7),
            collect(), 'percentage', null, 'Rickshaw garage spare battery stock'
        );
        $this->addGuarantorAndDocs($overdueLoan, 'Md. Mokbul Ahmed', 'Father', '01712345678', 'Halishahar, Chattogram');

        if ($overdueLoan && $overdueLoan->schedules()->exists() && ! \App\Models\LoanRepayment::where('loan_id', $overdueLoan->id)->exists()) {
            $installment = (float) $overdueLoan->installment_amount;
            $this->repay->collect($overdueLoan, [
                'amount' => round($installment * 0.35, 2),
                'collection_date' => $overdueLoan->schedules()->first()->due_date->toDateString(),
                'payment_method' => 'cash',
                'field_officer_id' => $overdueLoan->field_officer_id,
                'area_id' => $overdueLoan->area_id,
                'notes' => 'Partial installment payment; borrower reported delayed collection',
            ]);
        }

        // 6. Festival / Emergency Loan: Fixed Interest Mode (15 weeks, ৳1,500 fixed profit, 5 paid)
        if (isset($products['FL'])) {
            $loanFixed = $this->createLoan(
                $members[5], $products['FL'], $officers[4],
                15000, 15, 0, now()->subWeeks(5), now()->subWeeks(5),
                collect(range(1, 5)), 'fixed', 1500, 'Handicrafts production materials for Eid festival'
            );
            $this->addGuarantorAndDocs($loanFixed, 'Hosne Ara Begum', 'Sister', '01811234506', 'New Market, Chattogram');
        }

        // 7. SME Enterprise Loan: Reducing Interest Rate (12 months, 15% reducing rate, 2 paid)
        if (isset($products['SME'])) {
            $loanReducing = $this->createLoan(
                $members[6], $products['SME'], $officers[2],
                150000, 12, 15, now()->subMonths(2), now()->subMonths(2),
                collect(range(1, 2)), 'percentage', null, 'Hardware store inventory import & equipment'
            );
            $this->addGuarantorAndDocs($loanReducing, 'Md. Abdul Motaleb', 'Son', '01811234519', 'Agrabad, Chattogram');
        }

        // 8. Freshly Disbursed Loan (12 months, 0 installments paid, first due next month)
        $loanFresh = $this->createLoan(
            $members[7], $products['ML'], $officers[1],
            80000, 12, 20, now()->subDays(3), now()->addDays(27),
            collect(), 'percentage', null, 'Commercial catering oven and food transport van'
        );
        $this->addGuarantorAndDocs($loanFresh, 'Md. Harun Ur Rashid', 'Husband', '01811234513', 'Halishahar, Chattogram');

        // 9. Written-off Loan (Defaulted bad debt written off after 2 installments)
        $loanWrittenOff = $this->createLoan(
            $members[8], $products['WL'], $officers[4],
            40000, 20, 20, now()->subMonths(8), now()->subMonths(8),
            collect(range(1, 2)), 'percentage', null, 'Fruit import roadside shop setup'
        );
        $this->addGuarantorAndDocs($loanWrittenOff, 'Kulsum Bibi', 'Mother', '01711223344', 'New Market, Chattogram');

        if ($loanWrittenOff && ! in_array($loanWrittenOff->status, ['written_off', 'completed'])) {
            $loanWrittenOff->update([
                'status' => 'written_off',
                'written_off_amount' => $loanWrittenOff->outstanding,
                'write_off_reason' => 'Roadside fruit stall demolished in municipal clearance; borrower migrated permanently with untraceable contacts.',
                'written_off_by' => $manager->id,
                'written_off_at' => now()->subMonths(2),
                'closed_by' => $manager->id,
                'closed_at' => now()->subMonths(2),
                'closing_reason' => 'Bad debt written off upon management committee approval',
            ]);
        }
    }

    protected function addGuarantorAndDocs(?Loan $loan, string $name, string $relation, string $phone, string $address): void
    {
        if (! $loan) {
            return;
        }

        if ($loan->application) {
            LoanGuarantor::firstOrCreate(
                ['loan_application_id' => $loan->application->id, 'name' => $name],
                [
                    'relationship' => $relation,
                    'nid' => (string) (19850000000000000 + rand(100000, 999999)),
                    'mobile' => $phone,
                    'address' => $address,
                ]
            );

            LoanDocument::firstOrCreate(
                ['loan_application_id' => $loan->application->id, 'loan_id' => $loan->id, 'title' => 'Promissory Note & Borrower Agreement'],
                [
                    'type' => 'agreement',
                    'file_path' => 'demo/loan_promissory_note.pdf',
                    'notes' => 'Signed 300 Taka legal stamp agreement',
                    'created_by' => $loan->created_by ?? auth()->id(),
                ]
            );
        }
    }

    protected function seedLoanApplications(array $members, array $officers, User $manager): void
    {
        $products = LoanProduct::all()->keyBy('code');

        // Application 1: Submitted (Weekly Loan, awaiting manager approval)
        $this->createStandaloneApplication(
            member: $members[9], // Nasima Begum
            product: $products['WL'],
            officer: $officers[0],
            amount: 35000,
            term: 20,
            purpose: 'Purchase of industrial embroidery & zigzag sewing machine',
            status: 'submitted',
            date: now()->subDays(2),
            guarantor: ['name' => 'Md. Shakil', 'rel' => 'Son', 'phone' => '01811234510', 'addr' => 'Halishahar, Chattogram']
        );

        // Application 2: Under Review (Monthly Loan, awaiting manager verification)
        $this->createStandaloneApplication(
            member: $members[10], // Md. Delwar Hossain
            product: $products['ML'],
            officer: $officers[2],
            amount: 75000,
            term: 12,
            purpose: 'Hydraulic vehicle lift and diagnostic scanner for garage',
            status: 'under_review',
            date: now()->subDay(),
            guarantor: ['name' => 'Rasheda Begum', 'rel' => 'Wife', 'phone' => '01811234511', 'addr' => 'Agrabad, Chattogram']
        );

        // Application 3: Approved (Ready for cashier/manager disbursement!)
        $this->createStandaloneApplication(
            member: $members[11], // Salma Khatun
            product: $products['ML'],
            officer: $officers[4],
            amount: 50000,
            term: 12,
            purpose: 'Purchase of high-yield Australian dairy cow and feed stock',
            status: 'approved',
            date: now()->subDays(3),
            approvedBy: $manager,
            guarantor: ['name' => 'Md. Anwar Hossain', 'rel' => 'Husband', 'phone' => '01811234512', 'addr' => 'New Market, Chattogram']
        );

        // Application 4: Rejected (With documented credit assessment reason)
        $this->createStandaloneApplication(
            member: $members[12], // Md. Harun Ur Rashid
            product: $products['ML'],
            officer: $officers[0],
            amount: 100000,
            term: 12,
            purpose: 'Electronics retail shop expansion',
            status: 'rejected',
            date: now()->subDays(5),
            approvedBy: $manager,
            remarks: 'Verification failed: Applicant has multiple outstanding loans in two other microfinance NGOs with inadequate net cash surplus.',
            guarantor: ['name' => 'Morium Begum', 'rel' => 'Wife', 'phone' => '01811234514', 'addr' => 'Halishahar, Chattogram']
        );
    }

    protected function createStandaloneApplication(
        Member $member,
        LoanProduct $product,
        User $officer,
        float $amount,
        int $term,
        string $purpose,
        string $status,
        Carbon $date,
        ?User $approvedBy = null,
        ?string $remarks = null,
        ?array $guarantor = null
    ): LoanApplication {
        $appNo = $this->numbers->nextTransactionNumber('loan_application', 'LA-', true, $date->toDateString());

        $calcInstallment = $this->schedules->calculate(
            new Loan(['interest_type' => $product->interest_type, 'interest_mode' => $product->interest_mode, 'frequency' => $product->frequency]),
            $amount, $term, (float) $product->interest_rate, (float) ($product->fixed_interest_amount ?? 0)
        )[2];

        $application = LoanApplication::firstOrCreate(
            ['member_id' => $member->id, 'loan_product_id' => $product->id, 'requested_amount' => $amount, 'application_date' => $date->toDateString()],
            [
                'account_id' => $this->memberAccountId($member, true),
                'application_no' => $appNo,
                'purpose' => $purpose,
                'area_id' => $member->area_id,
                'field_officer_id' => $officer->id,
                'requested_term' => $term,
                'interest_mode' => $product->interest_mode ?? 'percentage',
                'interest_rate' => $product->interest_rate,
                'fixed_interest_amount' => $product->fixed_interest_amount,
                'installment_amount' => $calcInstallment,
                'status' => $status,
                'created_by' => $officer->id,
                'approved_amount' => $status === 'approved' ? $amount : null,
                'approved_interest_rate' => $status === 'approved' ? $product->interest_rate : null,
                'approved_term' => $status === 'approved' ? $term : null,
                'approved_installment' => $status === 'approved' ? $calcInstallment : null,
                'approved_by' => $approvedBy?->id,
                'approved_at' => $approvedBy ? now() : null,
                'remarks' => $remarks,
            ]
        );

        if ($guarantor) {
            LoanGuarantor::firstOrCreate(
                ['loan_application_id' => $application->id, 'name' => $guarantor['name']],
                [
                    'relationship' => $guarantor['rel'],
                    'nid' => (string) (19850000000000000 + rand(100000, 999999)),
                    'mobile' => $guarantor['phone'],
                    'address' => $guarantor['addr'],
                ]
            );
        }

        return $application;
    }

    protected function createLoan(
        Member $member,
        LoanProduct $product,
        User $officer,
        float $amount,
        int $term,
        float $rate,
        Carbon $disbursementDate,
        Carbon $firstDueDate,
        $paidInstallments,
        string $interestMode = 'percentage',
        ?float $fixedInterest = null,
        string $purpose = 'Business loan',
        float $fundAmountPerRepayment = 0.0
    ): ?Loan {
        $application = $this->createApplication(
            $member, $product, $officer, $amount, $term, $purpose,
            $disbursementDate, null, $interestMode, $fixedInterest, $rate
        );

        if ($application->loan) {
            return $application->loan;
        }

        $loan = $this->disburse->disburse($application, [
            'amount' => $amount,
            'interest_rate' => $rate,
            'interest_mode' => $interestMode,
            'fixed_interest_amount' => $fixedInterest,
            'term' => $term,
            'disbursement_date' => $disbursementDate->toDateString(),
            'first_due_date' => $firstDueDate->toDateString(),
            'payment_method' => 'cash',
            'notes' => 'Demo loan disbursement: ' . $product->name,
        ]);

        if ($paidInstallments->isEmpty()) {
            return $loan;
        }

        $installment = (float) $loan->installment_amount;
        $schedules = $loan->schedules()->orderBy('installment_no')->get();

        foreach ($paidInstallments as $index) {
            $schedule = $schedules[$index - 1] ?? null;
            if (! $schedule) {
                break;
            }

            try {
                $this->repay->collect($loan, [
                    'amount' => round($installment, 2),
                    'fund_amount' => $fundAmountPerRepayment,
                    'collection_date' => $schedule->due_date->toDateString(),
                    'payment_method' => 'cash',
                    'field_officer_id' => $loan->field_officer_id,
                    'area_id' => $loan->area_id,
                    'notes' => 'Regular installment repayment ' . $index,
                ]);
            } catch (\RuntimeException $e) {
                $this->command->warn("  Loan {$loan->loan_no}: {$e->getMessage()}");
                break;
            }
        }

        return $loan;
    }

    protected function createApplication(
        Member $member,
        LoanProduct $product,
        User $officer,
        float $amount,
        int $term,
        string $purpose,
        Carbon $applicationDate,
        ?User $manager,
        string $interestMode = 'percentage',
        ?float $fixedInterest = null,
        ?float $rate = null
    ): LoanApplication {
        $interestRate = $rate ?? $product->interest_rate;
        $calcInstallment = $this->schedules->calculate(
            new Loan(['interest_type' => $product->interest_type, 'interest_mode' => $interestMode, 'frequency' => $product->frequency]),
            $amount, $term, (float) $interestRate, (float) ($fixedInterest ?? 0)
        )[2];

        $application = LoanApplication::firstOrCreate(
            [
                'member_id' => $member->id,
                'loan_product_id' => $product->id,
                'requested_amount' => $amount,
                'requested_term' => $term,
            ],
            [
                'account_id' => $this->memberAccountId($member, true),
                'application_no' => $this->numbers->nextTransactionNumber('loan_application', 'LA-', true, $applicationDate->toDateString()),
                'purpose' => $purpose,
                'area_id' => $member->area_id,
                'field_officer_id' => $officer->id,
                'interest_mode' => $interestMode,
                'interest_rate' => $interestMode === 'percentage' ? $interestRate : null,
                'fixed_interest_amount' => $interestMode === 'fixed' ? $fixedInterest : null,
                'installment_amount' => $calcInstallment,
                'application_date' => $applicationDate->toDateString(),
                'status' => 'approved',
                'created_by' => $officer->id,
                'approved_amount' => $amount,
                'approved_interest_rate' => $interestRate,
                'approved_term' => $term,
                'approved_installment' => $calcInstallment,
                'approved_by' => $manager?->id ?? $officer->id,
                'approved_at' => $applicationDate,
            ]
        );

        return $application;
    }

    protected function seedSettlements(array $officers, User $manager): void
    {
        $date = now()->toDateString();

        // Officer 0 and Officer 1: daily collection submitted & received by manager
        foreach ([$officers[0], $officers[1]] as $officer) {
            $totals = $this->settlements->computeTotals($officer, $date);

            if ($totals['total_collection'] <= 0) {
                continue;
            }

            $settlementNo = $this->numbers->nextTransactionNumber('settlement', 'STL-', true, $date);

            $settlement = FieldOfficerSettlement::firstOrCreate(
                ['field_officer_id' => $officer->id, 'settlement_date' => $date],
                [
                    'settlement_no' => $settlementNo,
                    'savings_collection' => $totals['savings_collection'],
                    'loan_collection' => $totals['loan_collection'],
                    'other_collection' => $totals['other_collection'],
                    'total_collection' => $totals['total_collection'],
                    'cash_submitted' => $totals['total_collection'],
                    'remaining_cash' => 0,
                    'status' => 'submitted',
                    'notes' => "Daily cash settlement for {$officer->name}",
                ]
            );

            if ($settlement->wasRecentlyCreated) {
                $this->settlements->receive($settlement);
                $this->command->info("  Settlement {$settlementNo} received for {$officer->name} (৳" . number_format($totals['total_collection'], 2) . ')');
            }
        }

        // Officer 2: daily collection submitted but PENDING acceptance by manager
        if (isset($officers[2])) {
            $officer = $officers[2];
            $totals = $this->settlements->computeTotals($officer, $date);

            if ($totals['total_collection'] > 0) {
                $settlementNo = $this->numbers->nextTransactionNumber('settlement', 'STL-', true, $date);

                FieldOfficerSettlement::firstOrCreate(
                    ['field_officer_id' => $officer->id, 'settlement_date' => $date],
                    [
                        'settlement_no' => $settlementNo,
                        'savings_collection' => $totals['savings_collection'],
                        'loan_collection' => $totals['loan_collection'],
                        'other_collection' => $totals['other_collection'],
                        'total_collection' => $totals['total_collection'],
                        'cash_submitted' => $totals['total_collection'],
                        'remaining_cash' => 0,
                        'status' => 'submitted',
                        'notes' => "Awaiting manager receipt confirmation for {$officer->name}",
                    ]
                );
                $this->command->info("  Settlement {$settlementNo} submitted (Pending approval) for {$officer->name}");
            }
        }
    }
}