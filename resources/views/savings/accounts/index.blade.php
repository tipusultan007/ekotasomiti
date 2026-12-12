@extends('layouts.app')

@section('title', __('Savings Accounts'))

@push('styles')
<style>
    .dropdown-toggle-no-caret::after {
        display: none !important;
    }
</style>
@endpush

@section('content')
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
    <div>
        <h4 class="mb-1 fw-bold text-dark d-flex align-items-center gap-2">
            <span class="p-2 rounded-3 bg-primary-subtle text-primary d-inline-flex align-items-center justify-content-center" style="width: 36px; height: 36px;">
                <i class="bi bi-wallet2 fs-5"></i>
            </span>
            <span>{{ __('Savings Accounts List') }}</span>
        </h4>
        <div class="text-muted small">{{ __('Manage all member savings accounts, check balances, and track account status') }}</div>
    </div>
    <div class="d-flex align-items-center gap-2 flex-wrap">
        <a href="{{ route('savings.deposits.index') }}" class="btn btn-outline-secondary btn-sm rounded-pill px-3 fw-semibold">
            <i class="bi bi-cash-coin me-1"></i>{{ __('Deposits') }}
        </a>
        <a href="{{ route('savings.withdrawals.index') }}" class="btn btn-outline-secondary btn-sm rounded-pill px-3 fw-semibold">
            <i class="bi bi-cash-stack me-1"></i>{{ __('Withdrawals') }}
        </a>
        <a href="{{ route('savings.accounts.create') }}" class="btn btn-primary btn-sm rounded-pill px-3 fw-semibold shadow-sm">
            <i class="bi bi-plus-lg me-1"></i>{{ __('Open Account') }}
        </a>
    </div>
</div>

{{-- KPI STATS CARDS --}}
<div class="row g-3 mb-4">
    <div class="col-6 col-lg-4">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #3b82f6 !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Total Accounts') }}</span>
                    <span class="badge bg-primary-subtle text-primary rounded-pill px-2 py-1"><i class="bi bi-person-lines-fill"></i></span>
                </div>
                <div class="fs-4 fw-bold text-dark">{{ number_format($stats['totalAccounts']) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Filtered accounts') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-4">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #16a34a !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Active Accounts') }}</span>
                    <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1"><i class="bi bi-check-circle"></i></span>
                </div>
                <div class="fs-4 fw-bold text-success">{{ number_format($stats['activeAccounts']) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Currently active') }}</div>
            </div>
        </div>
    </div>
    <div class="col-12 col-lg-4">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #059669 !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Total Savings Balance') }}</span>
                    <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1"><i class="bi bi-wallet-fill"></i></span>
                </div>
                <div class="fs-4 fw-bold text-success">৳{{ number_format($stats['totalBalance'], 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Member deposits balance') }}</div>
            </div>
        </div>
    </div>
</div>

{{-- SEARCH & FILTER FORM --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px;">
    <div class="card-body p-3 p-md-4">
        <form method="GET" action="{{ route('savings.accounts.index') }}">
            <div class="row g-2 align-items-end">
                <div class="col-12 col-sm-6 col-md-3">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Search') }}</label>
                    <div class="input-group input-group-sm">
                        <span class="input-group-text bg-light border-end-0"><i class="bi bi-search"></i></span>
                        <input type="text" name="search" class="form-control border-start-0" placeholder="{{ __('A/C, Name, Mobile, Member No...') }}" value="{{ request('search') }}">
                    </div>
                </div>
                <div class="col-6 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Frequency') }}</label>
                    <select name="frequency" class="form-select form-select-sm">
                        <option value="">{{ __('All Frequencies') }}</option>
                        <option value="daily" @selected(request('frequency') === 'daily')>{{ __('Daily Savings') }}</option>
                        <option value="weekly" @selected(request('frequency') === 'weekly')>{{ __('Weekly Savings') }}</option>
                        <option value="monthly" @selected(request('frequency') === 'monthly')>{{ __('Monthly Savings') }}</option>
                    </select>
                </div>
                <div class="col-6 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Program') }}</label>
                    <select name="program_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Programs') }}</option>
                        @foreach ($programs as $program)
                            <option value="{{ $program->id }}" @selected(request('program_id') == $program->id)>{{ __($program->name) }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-6 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Area') }}</label>
                    <select name="area_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Areas') }}</option>
                        @foreach ($areas as $area)
                            <option value="{{ $area->id }}" @selected(request('area_id') == $area->id)>{{ $area->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-6 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Status') }}</label>
                    <select name="status" class="form-select form-select-sm">
                        <option value="">{{ __('All Status') }}</option>
                        <option value="active" @selected(request('status') === 'active')>{{ __('Active') }}</option>
                        <option value="closed" @selected(request('status') === 'closed')>{{ __('Closed') }}</option>
                    </select>
                </div>
                <div class="col-12 col-sm-6 col-md-1 d-flex gap-1">
                    <button type="submit" class="btn btn-primary btn-sm w-100 fw-semibold" title="{{ __('Apply Filters') }}">
                        <i class="bi bi-funnel-fill"></i>
                    </button>
                    @if (request()->hasAny(['search', 'frequency', 'program_id', 'area_id', 'status', 'field_officer_id']))
                        <a href="{{ route('savings.accounts.index') }}" class="btn btn-outline-secondary btn-sm" title="{{ __('Reset') }}">
                            <i class="bi bi-x-lg"></i>
                        </a>
                    @endif
                </div>
            </div>
        </form>
    </div>
</div>

<div class="card shadow-sm">
    <div class="card-body p-0">
        <div class="table-responsive" style="min-height: 250px;">
            <table class="table table-hover align-middle mb-0">
                <thead>
                    <tr><th>{{ __('Account No') }}</th><th>{{ __('Member') }}</th><th>{{ __('Program') }}</th><th>{{ __('Area') }}</th><th class="text-end">{{ __('Balance') }}</th><th>{{ __('Status') }}</th><th class="text-end">{{ __('Actions') }}</th></tr>
                </thead>
                <tbody>
                    @forelse ($accounts as $account)
                        <tr>
                            <td class="fw-semibold">
                                <a href="{{ route('savings.accounts.transactions', $account) }}" class="text-primary text-decoration-none">
                                    <i class="bi bi-wallet2 me-1 text-muted"></i>{{ $account->account_no }}
                                </a>
                            </td>
                            <td><a href="{{ route('members.show', $account->member) }}">{{ $account->member->name }}</a></td>
                            <td>
                                @php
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
                                @endphp
                                <span class="badge {{ $badgeClass }} rounded-pill px-2.5 py-1 fw-medium" style="font-size: 0.78rem; {{ $customStyle }}">
                                    <i class="bi {{ $badgeIcon }} me-1"></i>{{ __($account->program->name) }}
                                </span>
                            </td>
                            <td>{{ $account->area?->name }}</td>
                            <td class="amount fw-semibold">৳{{ number_format($account->current_balance, 2) }}</td>
                            <td><span class="badge {{ $account->status === 'active' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary' }}">{{ __(ucfirst($account->status)) }}</span></td>
                            <td class="text-end">
                                <div class="dropdown">
                                    <button class="btn btn-sm btn-light border dropdown-toggle dropdown-toggle-no-caret px-2" type="button" data-bs-toggle="dropdown" aria-expanded="false" title="{{ __('Actions') }}">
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
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="7" class="text-center text-muted py-4">{{ __('No savings accounts found.') }}</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

{{ $accounts->links() }}
@endsection