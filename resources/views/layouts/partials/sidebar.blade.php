<aside class="sidebar" id="sidebar">
    <div class="brand">
        <i class="bi bi-bank2"></i>
        <span class="text-truncate">{{ \App\Models\Setting::get('org_name', config('app.name')) }}</span>
    </div>
    <nav class="nav flex-column mt-2 pb-4">
        {{-- Dashboard --}}
        <a href="{{ route('dashboard') }}" class="nav-link {{ request()->routeIs('dashboard') ? 'active' : '' }}">
            <i class="bi bi-speedometer2 me-2"></i>{{ __('Dashboard') }}
        </a>

        {{-- 1. Collection / আদায় ও কালেকশন --}}
        @canany(['make deposits', 'collect repayments', 'manage savings accounts', 'manage loans', 'manage settlements'])
            <div class="nav-section">{{ __('Collection') }}</div>

            @can('make deposits')
                <a href="{{ route('collection.savings.sheet', 'daily') }}" class="nav-link {{ request()->routeIs('collection.savings.sheet') ? 'active' : '' }}">
                    <i class="bi bi-box-arrow-in-down me-2"></i>{{ __('Savings Collection') }}
                </a>
            @endcan

            @can('collect repayments')
                <a href="{{ route('collection.loans.sheet', 'daily') }}" class="nav-link {{ request()->routeIs('collection.loans.sheet') ? 'active' : '' }}">
                    <i class="bi bi-journal-arrow-down me-2"></i>{{ __('Loan Collection') }}
                </a>
            @endcan

            @canany(['manage savings accounts', 'make deposits', 'manage withdrawals'])
                @php
                    $isSavingsListActive = request()->routeIs('collection.savings.list');
                @endphp
                <a class="nav-link dropdown-toggle-custom d-flex justify-content-between align-items-center {{ $isSavingsListActive ? '' : 'collapsed' }}"
                   data-bs-toggle="collapse"
                   href="#submenuSavingsList"
                   role="button"
                   aria-expanded="{{ $isSavingsListActive ? 'true' : 'false' }}">
                    <span><i class="bi bi-piggy-bank me-2"></i>{{ __('Savings Collection List') }}</span>
                    <i class="bi bi-chevron-down sub-arrow"></i>
                </a>
                <div class="collapse {{ $isSavingsListActive ? 'show' : '' }}" id="submenuSavingsList">
                    <div class="nav flex-column py-1">
                        <a href="{{ route('collection.savings.list', ['tab' => 'daily']) }}"
                           class="nav-link nav-sublink {{ request()->routeIs('collection.savings.list') && (request('tab', request('frequency', 'daily')) === 'daily') ? 'active' : '' }}">
                            <i class="bi bi-calendar-day me-2"></i>{{ __('Daily Savings') }}
                        </a>
                        <a href="{{ route('collection.savings.list', ['tab' => 'weekly']) }}"
                           class="nav-link nav-sublink {{ request()->routeIs('collection.savings.list') && (request('tab', request('frequency')) === 'weekly') ? 'active' : '' }}">
                            <i class="bi bi-calendar-week me-2"></i>{{ __('Weekly Savings') }}
                        </a>
                        <a href="{{ route('collection.savings.list', ['tab' => 'monthly']) }}"
                           class="nav-link nav-sublink {{ request()->routeIs('collection.savings.list') && (request('tab', request('frequency')) === 'monthly') ? 'active' : '' }}">
                            <i class="bi bi-calendar-month me-2"></i>{{ __('Monthly Savings') }}
                        </a>
                    </div>
                </div>
            @endcanany

            @canany(['manage loans', 'manage loan applications', 'collect repayments'])
                @php
                    $isLoanListActive = request()->routeIs('collection.loans.list');
                @endphp
                <a class="nav-link dropdown-toggle-custom d-flex justify-content-between align-items-center {{ $isLoanListActive ? '' : 'collapsed' }}"
                   data-bs-toggle="collapse"
                   href="#submenuLoanList"
                   role="button"
                   aria-expanded="{{ $isLoanListActive ? 'true' : 'false' }}">
                    <span><i class="bi bi-credit-card me-2"></i>{{ __('Loan Collection List') }}</span>
                    <i class="bi bi-chevron-down sub-arrow"></i>
                </a>
                <div class="collapse {{ $isLoanListActive ? 'show' : '' }}" id="submenuLoanList">
                    <div class="nav flex-column py-1">
                        <a href="{{ route('collection.loans.list', ['tab' => 'daily']) }}"
                           class="nav-link nav-sublink {{ request()->routeIs('collection.loans.list') && (request('tab', request('frequency', 'daily')) === 'daily') ? 'active' : '' }}">
                            <i class="bi bi-calendar-day me-2"></i>{{ __('Daily Loan') }}
                        </a>
                        <a href="{{ route('collection.loans.list', ['tab' => 'weekly']) }}"
                           class="nav-link nav-sublink {{ request()->routeIs('collection.loans.list') && (request('tab', request('frequency')) === 'weekly') ? 'active' : '' }}">
                            <i class="bi bi-calendar-week me-2"></i>{{ __('Weekly Loan') }}
                        </a>
                        <a href="{{ route('collection.loans.list', ['tab' => 'monthly']) }}"
                           class="nav-link nav-sublink {{ request()->routeIs('collection.loans.list') && (request('tab', request('frequency')) === 'monthly') ? 'active' : '' }}">
                            <i class="bi bi-calendar-month me-2"></i>{{ __('Monthly Loan') }}
                        </a>
                    </div>
                </div>
            @endcanany

            @can('manage settlements')
                <a href="{{ route('collection.settlements.index') }}" class="nav-link {{ request()->routeIs('collection.settlements.*') ? 'active' : '' }}">
                    <i class="bi bi-person-check me-2"></i>{{ __('Officer Settlement') }}
                </a>
            @endcan
        @endcanany

        {{-- 2. Members & Accounts / সদস্য ও হিসাব --}}
        @canany(['manage members', 'view members', 'manage savings accounts', 'manage loans', 'collect repayments'])
            <div class="nav-section">{{ __('Members & Accounts') }}</div>

            @canany(['manage members', 'view members'])
                <a href="{{ route('members.index') }}" class="nav-link {{ request()->routeIs('members.*', 'onboarding.*') ? 'active' : '' }}">
                    <i class="bi bi-people me-2"></i>{{ __('All Members') }}
                </a>
            @endcanany

            @canany(['manage members', 'view members'])
                <a href="{{ route('accounts.index') }}" class="nav-link {{ request()->routeIs('accounts.index', 'accounts.show') ? 'active' : '' }}">
                    <i class="bi bi-journal-bookmark me-2"></i>{{ __('Member Accounts') }}
                </a>
            @endcanany

            @can('manage savings accounts')
                <a href="{{ route('savings.accounts.index') }}" class="nav-link {{ request()->routeIs('savings.accounts.*') && !request()->routeIs('collection.savings.list') ? 'active' : '' }}">
                    <i class="bi bi-wallet2 me-2"></i>{{ __('Savings Accounts') }}
                </a>
            @endcan

            @can('manage loans')
                <a href="{{ route('loans.index') }}" class="nav-link {{ request()->routeIs('loans.index', 'loans.show', 'loans.edit') && !request()->routeIs('collection.loans.list', 'loans.overdue') ? 'active' : '' }}">
                    <i class="bi bi-cash-stack me-2"></i>{{ __('Loan Accounts') }}
                </a>
            @endcan

            @canany(['manage loans', 'manage loan applications', 'collect repayments'])
                <a href="{{ route('loans.overdue') }}" class="nav-link {{ request()->routeIs('loans.overdue') ? 'active' : '' }}">
                    <i class="bi bi-exclamation-triangle me-2 text-warning"></i>{{ __('Overdue Loans') }}
                </a>
            @endcanany
        @endcanany

        {{-- 3. Finance & Cash / অর্থ ও ক্যাশ --}}
        @canany(['manage cash', 'manage expenses', 'manage income', 'manage funds'])
            <div class="nav-section">{{ __('Finance & Cash') }}</div>

            @can('manage cash')
                <a href="{{ route('cash.register') }}" class="nav-link {{ request()->routeIs('cash.register') ? 'active' : '' }}">
                    <i class="bi bi-safe me-2"></i>{{ __('Cash Register') }}
                </a>
            @endcan

            @can('manage income')
                <a href="{{ route('cash.incomes.index') }}" class="nav-link {{ request()->routeIs('cash.incomes.*', 'cash.income-categories.*') ? 'active' : '' }}">
                    <i class="bi bi-arrow-down-left-circle me-2"></i>{{ __('Income') }}
                </a>
            @endcan

            @can('manage expenses')
                <a href="{{ route('cash.expenses.index') }}" class="nav-link {{ request()->routeIs('cash.expenses.*', 'cash.expense-categories.*') ? 'active' : '' }}">
                    <i class="bi bi-arrow-up-right-circle me-2"></i>{{ __('Expenses') }}
                </a>
            @endcan

            @php
                $isFundsActive = request()->routeIs('funds.*');
            @endphp
            <a class="nav-link dropdown-toggle-custom d-flex justify-content-between align-items-center {{ $isFundsActive ? '' : 'collapsed' }}"
               data-bs-toggle="collapse"
               href="#submenuFunds"
               role="button"
               aria-expanded="{{ $isFundsActive ? 'true' : 'false' }}">
                <span><i class="bi bi-heart-pulse me-2"></i>{{ __('Funds & Welfare') }}</span>
                <i class="bi bi-chevron-down sub-arrow"></i>
            </a>
            <div class="collapse {{ $isFundsActive ? 'show' : '' }}" id="submenuFunds">
                <div class="nav flex-column py-1">
                    <a href="{{ route('funds.index') }}" class="nav-link nav-sublink {{ request()->routeIs('funds.index', 'funds.show', 'funds.create', 'funds.edit') ? 'active' : '' }}">
                        <i class="bi bi-list-ul me-2"></i>{{ __('Funds List') }}
                    </a>
                    <a href="{{ route('funds.disburse-form') }}" class="nav-link nav-sublink {{ request()->routeIs('funds.disburse-form') ? 'active' : '' }}">
                        <i class="bi bi-box-arrow-up-right me-2"></i>{{ __('Spend from Fund') }}
                    </a>
                </div>
            </div>
        @endcanany

        {{-- 4. Reports / রিপোর্টস --}}
        @can('view reports')
            <div class="nav-section">{{ __('Reports') }}</div>

            <a href="{{ route('reports.summary') }}" class="nav-link {{ request()->routeIs('reports.summary') ? 'active' : '' }}">
                <i class="bi bi-calculator me-2"></i>{{ __('Profit & Loss') }}
            </a>
            <a href="{{ route('reports.savings') }}" class="nav-link {{ request()->routeIs('reports.savings') ? 'active' : '' }}">
                <i class="bi bi-file-earmark-bar-graph me-2"></i>{{ __('Savings Reports') }}
            </a>
            <a href="{{ route('reports.loans') }}" class="nav-link {{ request()->routeIs('reports.loans') ? 'active' : '' }}">
                <i class="bi bi-file-earmark-text me-2"></i>{{ __('Loan Reports') }}
            </a>
            <a href="{{ route('reports.areas') }}" class="nav-link {{ request()->routeIs('reports.areas') ? 'active' : '' }}">
                <i class="bi bi-geo me-2"></i>{{ __('Area Reports') }}
            </a>
            <a href="{{ route('reports.officers') }}" class="nav-link {{ request()->routeIs('reports.officers') ? 'active' : '' }}">
                <i class="bi bi-person-lines-fill me-2"></i>{{ __('Field Officer Reports') }}
            </a>
            <a href="{{ route('reports.index') }}" class="nav-link {{ request()->routeIs('reports.index') ? 'active' : '' }}">
                <i class="bi bi-grid me-2"></i>{{ __('All Reports') }}
            </a>
        @endcan

        {{-- 5. Administration & Settings / প্রশাসন ও সেটিংস --}}
        @canany(['manage areas', 'manage field officers', 'manage savings programs', 'manage loan products', 'manage settings', 'manage users', 'view audit logs'])
            <div class="nav-section">{{ __('Administration & Settings') }}</div>

            @can('manage areas')
                <a href="{{ route('areas.index') }}" class="nav-link {{ request()->routeIs('areas.*') ? 'active' : '' }}">
                    <i class="bi bi-geo-alt me-2"></i>{{ __('Areas') }}
                </a>
            @endcan

            @canany(['manage savings programs', 'manage loan products'])
                @php
                    $isProgramsActive = request()->routeIs('savings.programs.*', 'loans.products.*');
                @endphp
                <a class="nav-link dropdown-toggle-custom d-flex justify-content-between align-items-center {{ $isProgramsActive ? '' : 'collapsed' }}"
                   data-bs-toggle="collapse"
                   href="#submenuPrograms"
                   role="button"
                   aria-expanded="{{ $isProgramsActive ? 'true' : 'false' }}">
                    <span><i class="bi bi-sliders me-2"></i>{{ __('Savings & Loan Programs') }}</span>
                    <i class="bi bi-chevron-down sub-arrow"></i>
                </a>
                <div class="collapse {{ $isProgramsActive ? 'show' : '' }}" id="submenuPrograms">
                    <div class="nav flex-column py-1">
                        <a href="{{ route('savings.programs.index') }}" class="nav-link nav-sublink {{ request()->routeIs('savings.programs.*') ? 'active' : '' }}">
                            <i class="bi bi-collection me-2"></i>{{ __('Savings Programs') }}
                        </a>
                        <a href="{{ route('loans.products.index') }}" class="nav-link nav-sublink {{ request()->routeIs('loans.products.*') ? 'active' : '' }}">
                            <i class="bi bi-briefcase me-2"></i>{{ __('Loan Products') }}
                        </a>
                    </div>
                </div>
            @endcanany

            @canany(['manage users', 'manage field officers'])
                <a href="{{ route('users.index') }}" class="nav-link {{ request()->routeIs('users.*') ? 'active' : '' }}">
                    <i class="bi bi-people-fill me-2"></i>{{ __('Users') }}
                </a>
            @endcanany

            @can('manage settings')
                <a href="{{ route('settings.index') }}" class="nav-link {{ request()->routeIs('settings.*') ? 'active' : '' }}">
                    <i class="bi bi-gear me-2"></i>{{ __('Settings') }}
                </a>
                <a href="{{ route('permissions.index') }}" class="nav-link {{ request()->routeIs('permissions.*') ? 'active' : '' }}">
                    <i class="bi bi-shield-lock me-2"></i>{{ __('Permissions') }}
                </a>
            @endcan

            @can('view audit logs')
                <a href="{{ route('audit.index') }}" class="nav-link {{ request()->routeIs('audit.*') ? 'active' : '' }}">
                    <i class="bi bi-clock-history me-2"></i>{{ __('Activity Log') }}
                </a>
            @endcan
        @endcanany
    </nav>
</aside>
<div class="sidebar-backdrop"></div>
