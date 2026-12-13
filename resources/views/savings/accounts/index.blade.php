@extends('layouts.app')

@section('title', __('Savings Accounts'))

@push('styles')
<style>
    .dropdown-toggle-no-caret::after {
        display: none !important;
    }
    .savings-kpi-card {
        border-radius: 14px;
        border: 1px solid #e2e8f0;
        background: #ffffff;
        transition: transform 0.15s ease, box-shadow 0.15s ease;
    }
    .savings-kpi-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 8px 20px -6px rgba(15, 23, 42, 0.08) !important;
    }
    .freq-pill-nav .nav-link {
        border-radius: 999px;
        font-size: 0.85rem;
        font-weight: 600;
        color: #475569;
        padding: 0.42rem 1rem;
        border: 1px solid transparent;
    }
    .freq-pill-nav .nav-link:hover {
        background: #f1f5f9;
        color: #0f172a;
    }
    .freq-pill-nav .nav-link.active {
        background: #2563eb;
        color: #ffffff;
        box-shadow: 0 4px 10px -2px rgba(37, 99, 235, 0.35);
    }
    .member-avatar-sm {
        width: 36px;
        height: 36px;
        border-radius: 50%;
        font-size: 0.85rem;
        font-weight: 700;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        flex-shrink: 0;
    }
    .savings-table thead th {
        font-size: 0.74rem;
        text-transform: uppercase;
        letter-spacing: 0.04em;
        color: #64748b;
        font-weight: 700;
        background: #f8fafc;
        border-bottom: 1px solid #e2e8f0;
        padding-top: 0.75rem;
        padding-bottom: 0.75rem;
    }
    .savings-table tbody td {
        padding-top: 0.85rem;
        padding-bottom: 0.85rem;
        border-bottom: 1px solid #f1f5f9;
    }
    .status-dot {
        width: 7px;
        height: 7px;
        border-radius: 50%;
        display: inline-block;
    }
</style>
@endpush

@section('content')
@php
    $currentFreq = request('frequency', '');
    $closedCount = max(0, ($stats['totalAccounts'] ?? 0) - ($stats['activeAccounts'] ?? 0));
    $activePct = ($stats['totalAccounts'] ?? 0) > 0
        ? round((($stats['activeAccounts'] ?? 0) / $stats['totalAccounts']) * 100)
        : 0;
    $hasFilters = request()->hasAny(['search', 'program_id', 'area_id', 'status', 'field_officer_id']);
@endphp

{{-- PAGE HEADER --}}
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
    <div>
        <h4 class="mb-1 fw-bold text-dark d-flex align-items-center gap-2">
            <span class="p-2 rounded-3 bg-primary-subtle text-primary d-inline-flex align-items-center justify-content-center" style="width: 38px; height: 38px;">
                <i class="bi bi-wallet2 fs-5"></i>
            </span>
            <span>{{ __('Savings Accounts') }}</span>
        </h4>
        <div class="text-muted small">{{ __('Manage all member savings accounts, check balances, and track account status') }}</div>
    </div>
    <div class="d-flex align-items-center gap-2 flex-wrap">
        <a href="{{ route('savings.deposits.index') }}" class="btn btn-outline-success btn-sm rounded-pill px-3 fw-semibold">
            <i class="bi bi-arrow-down-circle me-1"></i>{{ __('Deposits') }}
        </a>
        <a href="{{ route('savings.withdrawals.index') }}" class="btn btn-outline-secondary btn-sm rounded-pill px-3 fw-semibold">
            <i class="bi bi-arrow-up-circle me-1"></i>{{ __('Withdrawals') }}
        </a>
        <a href="{{ route('savings.accounts.create') }}" class="btn btn-primary btn-sm rounded-pill px-3 fw-semibold shadow-sm">
            <i class="bi bi-plus-lg me-1"></i>{{ __('Open Account') }}
        </a>
    </div>
</div>

{{-- KPI STATS CARDS --}}
<div class="row g-3 mb-4">
    <div class="col-6 col-xl-3">
        <div class="card savings-kpi-card shadow-sm h-100" style="border-left: 4px solid #2563eb !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="text-muted small fw-semibold">{{ __('Total Accounts') }}</span>
                    <span class="badge bg-primary-subtle text-primary rounded-pill px-2 py-1"><i class="bi bi-wallet2"></i></span>
                </div>
                <div class="fs-4 fw-bold text-dark">{{ number_format($stats['totalAccounts']) }}</div>
                <div class="text-muted small" style="font-size: 0.74rem;">{{ __('Matching current filter') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="card savings-kpi-card shadow-sm h-100" style="border-left: 4px solid #16a34a !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="text-muted small fw-semibold">{{ __('Active Accounts') }}</span>
                    <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1"><i class="bi bi-check-circle-fill"></i></span>
                </div>
                <div class="fs-4 fw-bold text-success">{{ number_format($stats['activeAccounts']) }}</div>
                <div class="text-muted small" style="font-size: 0.74rem;">{{ $activePct }}% {{ __('of total accounts') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="card savings-kpi-card shadow-sm h-100" style="border-left: 4px solid #64748b !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="text-muted small fw-semibold">{{ __('Closed Accounts') }}</span>
                    <span class="badge bg-secondary-subtle text-secondary rounded-pill px-2 py-1"><i class="bi bi-archive"></i></span>
                </div>
                <div class="fs-4 fw-bold text-secondary">{{ number_format($closedCount) }}</div>
                <div class="text-muted small" style="font-size: 0.74rem;">{{ __('Inactive or settled') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="card savings-kpi-card shadow-sm h-100" style="border-left: 4px solid #059669 !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="text-muted small fw-semibold">{{ __('Total Savings Balance') }}</span>
                    <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1"><i class="bi bi-cash-stack"></i></span>
                </div>
                <div class="fs-4 fw-bold text-success">৳{{ number_format($stats['totalBalance'], 2) }}</div>
                <div class="text-muted small" style="font-size: 0.74rem;">{{ __('Member deposits balance') }}</div>
            </div>
        </div>
    </div>
</div>

{{-- FREQUENCY QUICK TABS + FILTER CARD --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important;">
    <div class="card-header bg-white border-bottom px-3 px-md-4 py-3 d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-2">
        <ul class="nav nav-pills freq-pill-nav gap-1">
            @foreach ([
                '' => ['label' => __('All'), 'icon' => 'bi-grid'],
                'daily' => ['label' => __('Daily Savings'), 'icon' => 'bi-calendar-day'],
                'weekly' => ['label' => __('Weekly Savings'), 'icon' => 'bi-calendar-week'],
                'monthly' => ['label' => __('Monthly Savings'), 'icon' => 'bi-calendar-month'],
            ] as $freqKey => $tab)
                @php
                    $tabUrl = route('savings.accounts.index', array_filter(array_merge(request()->except('page', 'frequency'), $freqKey !== '' ? ['frequency' => $freqKey] : [])));
                @endphp
                <li class="nav-item">
                    <a class="nav-link {{ $currentFreq === $freqKey ? 'active' : '' }}" href="{{ $tabUrl }}">
                        <i class="bi {{ $tab['icon'] }} me-1"></i>{{ $tab['label'] }}
                    </a>
                </li>
            @endforeach
        </ul>
        @if ($hasFilters || $currentFreq !== '')
            <a href="{{ route('savings.accounts.index') }}" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
                <i class="bi bi-arrow-counterclockwise me-1"></i>{{ __('Reset Filters') }}
            </a>
        @endif
    </div>
    <div class="card-body p-3 p-md-4">
        <form method="GET" action="{{ route('savings.accounts.index') }}">
            @if ($currentFreq !== '')
                <input type="hidden" name="frequency" value="{{ $currentFreq }}">
            @endif
            <div class="row g-2 align-items-end">
                <div class="col-12 col-md-4 col-lg-3">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Search') }}</label>
                    <div class="input-group input-group-sm">
                        <span class="input-group-text bg-light border-end-0 text-muted"><i class="bi bi-search"></i></span>
                        <input type="text" name="search" class="form-control border-start-0" placeholder="{{ __('A/C, Name, Mobile, Member No...') }}" value="{{ request('search') }}">
                    </div>
                </div>
                <div class="col-6 col-md-4 col-lg-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Program') }}</label>
                    <select name="program_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Programs') }}</option>
                        @foreach ($programs as $program)
                            <option value="{{ $program->id }}" @selected(request('program_id') == $program->id)>{{ __($program->name) }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-6 col-md-4 col-lg-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Area') }}</label>
                    <select name="area_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Areas') }}</option>
                        @foreach ($areas as $area)
                            <option value="{{ $area->id }}" @selected(request('area_id') == $area->id)>{{ $area->name }}</option>
                        @endforeach
                    </select>
                </div>
                @if (! auth()->user()->isFieldOfficer())
                    <div class="col-6 col-md-4 col-lg-2">
                        <label class="form-label text-muted small fw-semibold mb-1">{{ __('Field Officer') }}</label>
                        <select name="field_officer_id" class="form-select form-select-sm">
                            <option value="">{{ __('All Officers') }}</option>
                            @foreach ($officers as $officer)
                                <option value="{{ $officer->id }}" @selected(request('field_officer_id') == $officer->id)>{{ $officer->name }}</option>
                            @endforeach
                        </select>
                    </div>
                @endif
                <div class="col-6 col-md-4 col-lg-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Status') }}</label>
                    <select name="status" class="form-select form-select-sm">
                        <option value="">{{ __('All Status') }}</option>
                        <option value="active" @selected(request('status') === 'active')>{{ __('Active') }}</option>
                        <option value="closed" @selected(request('status') === 'closed')>{{ __('Closed') }}</option>
                    </select>
                </div>
                <div class="col-12 col-md-4 col-lg-1">
                    <button type="submit" class="btn btn-primary btn-sm w-100 fw-semibold">
                        <i class="bi bi-funnel-fill me-1"></i>{{ __('Filter') }}
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>

{{-- ACCOUNTS TABLE CARD --}}
<div class="card shadow-sm border-0" style="border-radius: 14px; border: 1px solid #e2e8f0 !important; overflow: hidden;">
    <div class="card-header bg-white border-bottom px-3 px-md-4 py-3 d-flex justify-content-between align-items-center">
        <div class="d-flex align-items-center gap-2">
            <h6 class="mb-0 fw-bold text-dark">{{ __('Savings Accounts List') }}</h6>
            <span class="badge bg-light text-secondary border rounded-pill px-2.5 fw-semibold">{{ number_format($accounts->total()) }} {{ __('records') }}</span>
        </div>
        <div class="small text-muted d-none d-sm-block">
            {{ __('Page') }} {{ $accounts->currentPage() }} {{ __('of') }} {{ max(1, $accounts->lastPage()) }}
        </div>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive" style="min-height: 260px;">
            <table class="table table-hover align-middle mb-0 savings-table">
                <thead>
                    <tr>
                        <th class="ps-4">{{ __('Account & Member') }}</th>
                        <th>{{ __('Program') }}</th>
                        <th>{{ __('Area & Officer') }}</th>
                        <th>{{ __('Opened') }}</th>
                        <th class="text-end">{{ __('Balance') }}</th>
                        <th class="text-center">{{ __('Status') }}</th>
                        <th class="text-end pe-4">{{ __('Actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($accounts as $account)
                        @php
                            $mem = $account->member;
                            $freq = strtolower($account->program->frequency ?? '');
                            $badgeClass = match($freq) {
                                'daily' => 'bg-info-subtle text-info-emphasis border border-info-subtle',
                                'weekly' => 'bg-primary-subtle text-primary border border-primary-subtle',
                                'monthly' => 'border',
                                default => 'bg-secondary-subtle text-secondary border',
                            };
                            $badgeIcon = match($freq) {
                                'daily' => 'bi-calendar-day',
                                'weekly' => 'bi-calendar-week',
                                'monthly' => 'bi-calendar-month',
                                default => 'bi-wallet2',
                            };
                            $customStyle = $freq === 'monthly' ? 'background-color: #f3e8ff !important; color: #7e22ce !important; border-color: #e9d5ff !important;' : '';
                            $initial = mb_strtoupper(mb_substr($mem?->name ?? 'M', 0, 1));
                        @endphp
                        <tr>
                            <td class="ps-4">
                                <div class="d-flex align-items-center gap-2.5">
                                    @if ($mem?->photo_url)
                                        <img src="{{ $mem->photo_url }}" alt="{{ $mem->name }}" class="member-avatar-sm border" style="object-fit: cover;">
                                    @else
                                        <span class="member-avatar-sm bg-primary-subtle text-primary border border-primary-subtle">{{ $initial }}</span>
                                    @endif
                                    <div>
                                        <div class="d-flex align-items-center gap-2 flex-wrap">
                                            <a href="{{ route('savings.accounts.transactions', $account) }}" class="fw-bold font-monospace text-primary text-decoration-none">
                                                {{ $account->account_no }}
                                            </a>
                                            @if ($mem)
                                                <span class="text-muted">•</span>
                                                <a href="{{ route('members.show', $mem) }}" class="fw-semibold text-dark text-decoration-none">
                                                    {{ $mem->name }}
                                                </a>
                                            @endif
                                        </div>
                                        @if ($mem)
                                            <div class="text-muted small" style="font-size: 0.75rem;">
                                                <span><i class="bi bi-person-vcard me-1"></i>{{ $mem->member_no }}</span>
                                                @if ($mem->mobile)
                                                    <span class="ms-2"><i class="bi bi-telephone me-1"></i>{{ $mem->mobile }}</span>
                                                @endif
                                            </div>
                                        @endif
                                    </div>
                                </div>
                            </td>
                            <td>
                                <span class="badge {{ $badgeClass }} rounded-pill px-2.5 py-1 fw-medium" style="font-size: 0.76rem; {{ $customStyle }}">
                                    <i class="bi {{ $badgeIcon }} me-1"></i>{{ __($account->program->name ?? '') }}
                                </span>
                                @if (($account->expected_deposit ?? 0) > 0)
                                    <div class="text-muted small mt-1" style="font-size: 0.74rem;">
                                        ৳{{ number_format($account->expected_deposit, 0) }} / {{ __(ucfirst($freq ?: 'installment')) }}
                                    </div>
                                @endif
                            </td>
                            <td>
                                @if ($account->area)
                                    <span class="badge bg-light text-dark border fw-medium">{{ $account->area->name }}</span>
                                @else
                                    <span class="text-muted">—</span>
                                @endif
                                @if ($account->fieldOfficer)
                                    <div class="text-muted small mt-1" style="font-size: 0.74rem;">
                                        <i class="bi bi-person-badge me-1"></i>{{ $account->fieldOfficer->name }}
                                    </div>
                                @endif
                            </td>
                            <td class="small text-muted">
                                {{ $account->opening_date?->format('d M Y') ?? '—' }}
                            </td>
                            <td class="text-end">
                                <span class="fw-bold fs-6 {{ $account->current_balance > 0 ? 'text-success' : 'text-dark' }}">
                                    ৳{{ number_format($account->current_balance, 2) }}
                                </span>
                            </td>
                            <td class="text-center">
                                @if ($account->status === 'active')
                                    <span class="badge bg-success-subtle text-success rounded-pill px-2.5 py-1 d-inline-flex align-items-center gap-1.5">
                                        <span class="status-dot bg-success"></span>{{ __('Active') }}
                                    </span>
                                @else
                                    <span class="badge bg-secondary-subtle text-secondary rounded-pill px-2.5 py-1 d-inline-flex align-items-center gap-1.5">
                                        <span class="status-dot bg-secondary"></span>{{ __(ucfirst($account->status)) }}
                                    </span>
                                @endif
                            </td>
                            <td class="text-end pe-4">
                                <div class="d-inline-flex align-items-center gap-1">
                                    <a href="{{ route('savings.accounts.transactions', $account) }}" class="btn btn-sm btn-outline-primary rounded-pill px-2.5 py-1 fw-semibold" title="{{ __('View Ledger') }}">
                                        <i class="bi bi-receipt me-1"></i>{{ __('Ledger') }}
                                    </a>
                                    @if ($account->status === 'active')
                                        <a href="{{ route('savings.deposits.create', ['account_id' => $account->id]) }}" class="btn btn-sm btn-outline-success rounded-circle px-2 py-1" title="{{ __('Deposit') }}">
                                            <i class="bi bi-plus-lg"></i>
                                        </a>
                                    @endif
                                    <div class="dropdown">
                                        <button class="btn btn-sm btn-light border rounded-circle dropdown-toggle dropdown-toggle-no-caret px-2 py-1" type="button" data-bs-toggle="dropdown" aria-expanded="false" title="{{ __('More Actions') }}">
                                            <i class="bi bi-three-dots-vertical"></i>
                                        </button>
                                        <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0 py-2" style="min-width: 190px; border-radius: 12px; box-shadow: 0 10px 25px -5px rgba(0,0,0,0.1), 0 8px 10px -6px rgba(0,0,0,0.1) !important;">
                                            <li>
                                                <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('savings.accounts.transactions', $account) }}">
                                                    <i class="bi bi-eye text-primary"></i>
                                                    <span>{{ __('Savings Details') }}</span>
                                                </a>
                                            </li>
                                            @if ($account->status === 'active')
                                                <li>
                                                    <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('savings.deposits.create', ['account_id' => $account->id]) }}">
                                                        <i class="bi bi-cash-coin text-success"></i>
                                                        <span>{{ __('Deposit') }}</span>
                                                    </a>
                                                </li>
                                                <li>
                                                    <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('savings.withdrawals.create', ['account_id' => $account->id]) }}">
                                                        <i class="bi bi-cash-stack text-info"></i>
                                                        <span>{{ __('Withdraw') }}</span>
                                                    </a>
                                                </li>
                                            @endif
                                            @can('update', $account)
                                                <li>
                                                    <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('savings.accounts.edit', $account) }}">
                                                        <i class="bi bi-pencil text-secondary"></i>
                                                        <span>{{ __('Edit Account') }}</span>
                                                    </a>
                                                </li>
                                                @if ($account->status !== 'closed')
                                                    <li>
                                                        <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('savings.accounts.close-form', $account) }}">
                                                            <i class="bi bi-slash-circle text-warning"></i>
                                                            <span>{{ __('Close Account') }}</span>
                                                        </a>
                                                    </li>
                                                @endif
                                            @endcan
                                            @can('delete', $account)
                                                <li><hr class="dropdown-divider my-1"></li>
                                                <li>
                                                    <form action="{{ route('savings.accounts.destroy', $account) }}" method="POST"
                                                          data-confirm="{{ __('Delete savings account :no? This is permanent. Accounts with transactions cannot be deleted.', ['no' => $account->account_no]) }}">
                                                        @csrf
                                                        @method('DELETE')
                                                        <button type="submit" class="dropdown-item d-flex align-items-center gap-2 py-2 text-danger">
                                                            <i class="bi bi-trash"></i>
                                                            <span>{{ __('Delete Account') }}</span>
                                                        </button>
                                                    </form>
                                                </li>
                                            @endcan
                                        </ul>
                                    </div>
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center py-5 text-muted">
                                <div class="py-3">
                                    <i class="bi bi-wallet2 fs-1 opacity-50 d-block mb-2"></i>
                                    <h6 class="fw-bold text-dark mb-1">{{ __('No savings accounts found.') }}</h6>
                                    <p class="small text-muted mb-3">{{ __('Try adjusting your filters or open a new savings account.') }}</p>
                                    <a href="{{ route('savings.accounts.create') }}" class="btn btn-primary btn-sm rounded-pill px-3">
                                        <i class="bi bi-plus-lg me-1"></i>{{ __('Open Account') }}
                                    </a>
                                </div>
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if ($accounts->hasPages())
        <div class="card-footer bg-white border-top py-3 px-4 d-flex flex-column flex-sm-row justify-content-between align-items-center gap-2">
            <div class="small text-muted">
                {{ __('Showing') }} {{ $accounts->firstItem() }} {{ __('to') }} {{ $accounts->lastItem() }} {{ __('of') }} {{ $accounts->total() }} {{ __('entries') }}
            </div>
            <div>
                {{ $accounts->links() }}
            </div>
        </div>
    @endif
</div>
@endsection
