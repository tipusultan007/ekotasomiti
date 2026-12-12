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

        {{-- ১. মূল কার্যক্রম / Core Operations --}}
        <div class="nav-section">{{ __('Core Operations') }}</div>

        {{-- ১। সকল সদস্য --}}
        @canany(['manage members', 'view members'])
            <a href="{{ route('members.index') }}" class="nav-link {{ request()->routeIs('members.*', 'onboarding.*') ? 'active' : '' }}">
                <i class="bi bi-people me-2"></i>{{ __('All Members') }}
            </a>
        @endcanany

        {{-- ২। সঞ্চয় কালেকশন --}}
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

        {{-- ৩। ঋণ কালেকশন --}}
        @canany(['manage loans', 'manage loan applications', 'collect repayments'])
            @php
                $isLoanListActive = request()->routeIs('collection.loans.list', 'loans.overdue');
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
                    <a href="{{ route('loans.overdue') }}"
                       class="nav-link nav-sublink {{ request()->routeIs('loans.overdue') ? 'active' : '' }}">
                        <i class="bi bi-exclamation-triangle me-2 text-warning"></i>{{ __('Overdue Loans') }}
                    </a>
                </div>
            </div>
        @endcanany

        {{-- ৪। সঞ্চয় হিসাব তালিকা --}}
        @can('manage savings accounts')
            <a href="{{ route('savings.accounts.index') }}" class="nav-link {{ request()->routeIs('savings.accounts.*') && !request()->routeIs('collection.savings.list') ? 'active' : '' }}">
                <i class="bi bi-wallet2 me-2"></i>{{ __('Savings Accounts List') }}
            </a>
        @endcan

        {{-- ৫। ঋণ হিসাব তালিকা --}}
        @can('manage loans')
            <a href="{{ route('loans.index') }}" class="nav-link {{ request()->routeIs('loans.index', 'loans.show', 'loans.edit') && !request()->routeIs('collection.loans.list', 'loans.overdue') ? 'active' : '' }}">
                <i class="bi bi-cash-stack me-2"></i>{{ __('Loan Accounts List') }}
            </a>
        @endcan

        {{-- ৬। সঞ্চয় কালেকশন (the page containing collection form) --}}
        @can('make deposits')
            <a href="{{ route('collection.savings.sheet', 'daily') }}" class="nav-link {{ request()->routeIs('collection.savings.sheet') ? 'active' : '' }}">
                <i class="bi bi-box-arrow-in-down me-2"></i>{{ __('Savings Collection') }}
            </a>
        @endcan

        {{-- ৭। ঋন কালেকশন (the page containing collection form) --}}
        @can('collect repayments')
            <a href="{{ route('collection.loans.sheet', 'daily') }}" class="nav-link {{ request()->routeIs('collection.loans.sheet') ? 'active' : '' }}">
                <i class="bi bi-journal-arrow-down me-2"></i>{{ __('Loan Collection') }}
            </a>
        @endcan

        {{-- ২. অর্থ ও ক্যাশ / Finance & Cash --}}
        @canany(['manage settlements', 'manage cash', 'manage expenses', 'manage income', 'manage funds'])
            <div class="nav-section">{{ __('Finance & Cash') }}</div>

            {{-- ৬। তহবিল ও কল্যাণ --}}
            <a href="{{ route('funds.index') }}" class="nav-link {{ request()->routeIs('funds.index', 'funds.show', 'funds.create', 'funds.edit') ? 'active' : '' }}">
                <i class="bi bi-heart-pulse me-2"></i>{{ __('Funds & Welfare') }}
            </a>

            {{-- ৭। অফিসার ক্যাশ সমন্বয় --}}
            @can('manage settlements')
                <a href="{{ route('collection.settlements.index') }}" class="nav-link {{ request()->routeIs('collection.settlements.*') ? 'active' : '' }}">
                    <i class="bi bi-person-check me-2"></i>{{ __('Officer Settlement') }}
                </a>
            @endcan

            {{-- ৮। আয় --}}
            @can('manage income')
                <a href="{{ route('cash.incomes.index') }}" class="nav-link {{ request()->routeIs('cash.incomes.*', 'cash.income-categories.*') ? 'active' : '' }}">
                    <i class="bi bi-arrow-down-left-circle me-2"></i>{{ __('Income') }}
                </a>
            @endcan

            {{-- ৯। ব্যয় --}}
            @can('manage expenses')
                <a href="{{ route('cash.expenses.index') }}" class="nav-link {{ request()->routeIs('cash.expenses.*', 'cash.expense-categories.*') ? 'active' : '' }}">
                    <i class="bi bi-arrow-up-right-circle me-2"></i>{{ __('Expenses') }}
                </a>
            @endcan

            {{-- ১০। তহবিল থেকে ব্যয় --}}
            <a href="{{ route('funds.disburse-form') }}" class="nav-link {{ request()->routeIs('funds.disburse-form') ? 'active' : '' }}">
                <i class="bi bi-box-arrow-up-right me-2"></i>{{ __('Spend from Fund') }}
            </a>

            {{-- ক্যাশ রেজিস্টার --}}
            @can('manage cash')
                <a href="{{ route('cash.register') }}" class="nav-link {{ request()->routeIs('cash.register') ? 'active' : '' }}">
                    <i class="bi bi-safe me-2"></i>{{ __('Cash Register') }}
                </a>
            @endcan
        @endcanany

        {{-- ৩. রিপোর্টস / Reports --}}
        @can('view reports')
            <div class="nav-section">{{ __('Reports') }}</div>

            {{-- ১১। রিপোর্টস --}}
            @php
                $isReportsActive = request()->routeIs('reports.*');
            @endphp
            <a class="nav-link dropdown-toggle-custom d-flex justify-content-between align-items-center {{ $isReportsActive ? '' : 'collapsed' }}"
               data-bs-toggle="collapse"
               href="#submenuReports"
               role="button"
               aria-expanded="{{ $isReportsActive ? 'true' : 'false' }}">
                <span><i class="bi bi-bar-chart me-2"></i>{{ __('Reports') }}</span>
                <i class="bi bi-chevron-down sub-arrow"></i>
            </a>
            <div class="collapse {{ $isReportsActive ? 'show' : '' }}" id="submenuReports">
                <div class="nav flex-column py-1">
                    {{-- ১। সঞ্চয় রিপোর্টস --}}
                    <a href="{{ route('reports.savings') }}" class="nav-link nav-sublink {{ request()->routeIs('reports.savings') ? 'active' : '' }}">
                        <i class="bi bi-file-earmark-bar-graph me-2"></i>{{ __('Savings Reports') }}
                    </a>
                    {{-- ২। ঋণ রিপোর্টস --}}
                    <a href="{{ route('reports.loans') }}" class="nav-link nav-sublink {{ request()->routeIs('reports.loans') ? 'active' : '' }}">
                        <i class="bi bi-file-earmark-text me-2"></i>{{ __('Loan Reports') }}
                    </a>
                    {{-- ৩। এরিয়া রিপোর্টস --}}
                    <a href="{{ route('reports.areas') }}" class="nav-link nav-sublink {{ request()->routeIs('reports.areas') ? 'active' : '' }}">
                        <i class="bi bi-geo me-2"></i>{{ __('Area Reports') }}
                    </a>
                    {{-- ৪। ফিল্ড অফিসার রিপোর্টস --}}
                    <a href="{{ route('reports.officers') }}" class="nav-link nav-sublink {{ request()->routeIs('reports.officers') ? 'active' : '' }}">
                        <i class="bi bi-person-lines-fill me-2"></i>{{ __('Field Officer Reports') }}
                    </a>
                    {{-- ৫। লাভ ও ক্ষতি --}}
                    <a href="{{ route('reports.summary') }}" class="nav-link nav-sublink {{ request()->routeIs('reports.summary') ? 'active' : '' }}">
                        <i class="bi bi-calculator me-2"></i>{{ __('Profit & Loss') }}
                    </a>
                    {{-- সকল রিপোর্টস --}}
                    <a href="{{ route('reports.index') }}" class="nav-link nav-sublink {{ request()->routeIs('reports.index') ? 'active' : '' }}">
                        <i class="bi bi-grid me-2"></i>{{ __('All Reports') }}
                    </a>
                </div>
            </div>
        @endcan

        {{-- ৪. প্রশাসন ও কনফিগারেশন / Administration & Settings --}}
        @canany(['manage areas', 'manage field officers', 'manage savings programs', 'manage loan products', 'manage settings', 'manage users', 'view audit logs'])
            <div class="nav-section">{{ __('Administration & Settings') }}</div>

            {{-- ১২। এরিয়া --}}
            @can('manage areas')
                <a href="{{ route('areas.index') }}" class="nav-link {{ request()->routeIs('areas.*') ? 'active' : '' }}">
                    <i class="bi bi-geo-alt me-2"></i>{{ __('Areas') }}
                </a>
            @endcan

            {{-- ১৩। সঞ্চয় ও ঋন পোগ্রাম --}}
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

            {{-- ১৪। ব্যবহারকারী ও অফিসার --}}
            @canany(['manage users', 'manage field officers'])
                <a href="{{ route('users.index') }}" class="nav-link {{ request()->routeIs('users.*') ? 'active' : '' }}">
                    <i class="bi bi-people-fill me-2"></i>{{ __('Users') }}
                </a>
            @endcanany

            {{-- ১৫। সেটিংস --}}
            @can('manage settings')
                <a href="{{ route('settings.index') }}" class="nav-link {{ request()->routeIs('settings.*') ? 'active' : '' }}">
                    <i class="bi bi-gear me-2"></i>{{ __('Settings') }}
                </a>
            @endcan

            {{-- ১৬। অনুমতি --}}
            @can('manage settings')
                <a href="{{ route('permissions.index') }}" class="nav-link {{ request()->routeIs('permissions.*') ? 'active' : '' }}">
                    <i class="bi bi-shield-lock me-2"></i>{{ __('Permissions') }}
                </a>
            @endcan

            {{-- ১৭। অ্যাক্টিভিটি লগ --}}
            @can('view audit logs')
                <a href="{{ route('audit.index') }}" class="nav-link {{ request()->routeIs('audit.*') ? 'active' : '' }}">
                    <i class="bi bi-clock-history me-2"></i>{{ __('Activity Log') }}
                </a>
            @endcan
        @endcanany
    </nav>
</aside>
<div class="sidebar-backdrop"></div>