@extends('layouts.app')

@section('title', __('Member Accounts'))

@push('styles')
<style>
    .acc-kpi { border-radius: 14px; border: 1px solid #e2e8f0; }
    .acc-table thead th {
        font-size: 0.74rem; text-transform: uppercase; letter-spacing: 0.04em;
        color: #64748b; font-weight: 700; background: #f8fafc; white-space: nowrap;
    }
    .acc-table tbody td { padding-top: 0.8rem; padding-bottom: 0.8rem; }
    .acc-no { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-weight: 800; font-size: 1rem; }
    .holds-pills .nav-link {
        border-radius: 999px; font-size: 0.82rem; font-weight: 600; color: #475569; padding: 0.38rem 0.9rem;
    }
    .holds-pills .nav-link.active { background: #2563eb; color: #fff; }
</style>
@endpush

@section('content')
@php
    $holds = request('holds', '');
    $hasFilters = request()->hasAny(['search', 'area_id', 'status', 'holds', 'opened_from', 'opened_to']);
    $holdTabs = [
        '' => __('All'),
        'both' => __('Savings + Loan'),
        'savings' => __('Savings only'),
        'loan' => __('Loan only'),
        'any_loan' => __('Has active loan'),
        'empty' => __('Nothing active'),
    ];
@endphp

{{-- HEADER --}}
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
    <div>
        <h4 class="mb-1 fw-bold text-dark d-flex align-items-center gap-2">
            <span class="p-2 rounded-3 bg-primary-subtle text-primary d-inline-flex align-items-center justify-content-center" style="width: 38px; height: 38px;">
                <i class="bi bi-journal-bookmark fs-5"></i>
            </span>
            <span>{{ __('Member Accounts') }}</span>
        </h4>
        <div class="text-muted small">{{ __('Each account (passbook) holds a member\'s savings and loans under one number per area.') }}</div>
    </div>
    <div class="d-flex gap-2 flex-wrap">
        @can('manage savings accounts')
            <a href="{{ route('savings.accounts.create') }}" class="btn btn-outline-primary btn-sm rounded-pill px-3 fw-semibold">
                <i class="bi bi-plus-lg me-1"></i>{{ __('Add Savings') }}
            </a>
        @endcan
        @can('manage loans')
            <a href="{{ route('loans.applications.create') }}" class="btn btn-outline-success btn-sm rounded-pill px-3 fw-semibold">
                <i class="bi bi-plus-lg me-1"></i>{{ __('Add Loan') }}
            </a>
        @endcan
    </div>
</div>

{{-- KPIs --}}
<div class="row g-3 mb-4">
    <div class="col-6 col-xl-3">
        <div class="card acc-kpi shadow-sm h-100" style="border-left: 4px solid #2563eb !important;">
            <div class="card-body p-3">
                <div class="text-muted small fw-semibold mb-1">{{ __('Accounts') }}</div>
                <div class="fs-4 fw-bold">{{ number_format($stats['total']) }}</div>
                <div class="text-muted" style="font-size: 0.74rem;">{{ number_format($stats['active']) }} {{ __('active') }} · {{ number_format($stats['total'] - $stats['active']) }} {{ __('closed') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="card acc-kpi shadow-sm h-100" style="border-left: 4px solid #ea580c !important;">
            <div class="card-body p-3">
                <div class="text-muted small fw-semibold mb-1">{{ __('With active loan') }}</div>
                <div class="fs-4 fw-bold text-warning-emphasis">{{ number_format($stats['withLoan']) }}</div>
                <div class="text-muted" style="font-size: 0.74rem;">{{ __('Matching current filter') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="card acc-kpi shadow-sm h-100" style="border-left: 4px solid #16a34a !important;">
            <div class="card-body p-3">
                <div class="text-muted small fw-semibold mb-1">{{ __('Savings balance') }}</div>
                <div class="fs-4 fw-bold text-success">৳{{ number_format($stats['savingsBalance'], 2) }}</div>
                <div class="text-muted" style="font-size: 0.74rem;">{{ __('Active savings accounts') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-xl-3">
        <div class="card acc-kpi shadow-sm h-100" style="border-left: 4px solid #dc2626 !important;">
            <div class="card-body p-3">
                <div class="text-muted small fw-semibold mb-1">{{ __('Loan outstanding') }}</div>
                <div class="fs-4 fw-bold text-danger">৳{{ number_format($stats['loanOutstanding'], 2) }}</div>
                <div class="text-muted" style="font-size: 0.74rem;">{{ __('Active loans') }}</div>
            </div>
        </div>
    </div>
</div>

<div class="card shadow-sm border-0 rounded-4">
    {{-- FILTERS --}}
    <div class="card-body border-bottom pb-3">
        <ul class="nav holds-pills gap-1 mb-3 flex-wrap">
            @foreach ($holdTabs as $key => $label)
                <li class="nav-item">
                    <a class="nav-link {{ $holds === $key ? 'active' : '' }}"
                       href="{{ request()->fullUrlWithQuery(['holds' => $key ?: null, 'page' => null]) }}">{{ $label }}</a>
                </li>
            @endforeach
        </ul>

        <form method="GET" action="{{ route('accounts.index') }}" class="row g-2 align-items-end">
            @if ($holds)
                <input type="hidden" name="holds" value="{{ $holds }}">
            @endif
            <div class="col-12 col-lg-4">
                <label class="form-label small fw-semibold text-muted mb-1">{{ __('Search') }}</label>
                <div class="input-group">
                    <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
                    <input type="text" name="search" value="{{ request('search') }}" class="form-control"
                           placeholder="{{ __('Account no, member name or mobile') }}">
                </div>
            </div>
            <div class="col-6 col-lg-2">
                <label class="form-label small fw-semibold text-muted mb-1">{{ __('Area') }}</label>
                <select name="area_id" class="form-select">
                    <option value="">{{ __('All Areas') }}</option>
                    @foreach ($areas as $area)
                        <option value="{{ $area->id }}" @selected((string) request('area_id') === (string) $area->id)>{{ $area->name }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-6 col-lg-2">
                <label class="form-label small fw-semibold text-muted mb-1">{{ __('Status') }}</label>
                <select name="status" class="form-select">
                    <option value="">{{ __('All') }}</option>
                    <option value="active" @selected(request('status') === 'active')>{{ __('Active') }}</option>
                    <option value="closed" @selected(request('status') === 'closed')>{{ __('Closed') }}</option>
                </select>
            </div>
            <div class="col-6 col-lg-2">
                <label class="form-label small fw-semibold text-muted mb-1">{{ __('Opened from') }}</label>
                <input type="date" name="opened_from" value="{{ request('opened_from') }}" class="form-control">
            </div>
            <div class="col-6 col-lg-2">
                <label class="form-label small fw-semibold text-muted mb-1">{{ __('Opened to') }}</label>
                <input type="date" name="opened_to" value="{{ request('opened_to') }}" class="form-control">
            </div>
            <div class="col-6 col-lg-2">
                <label class="form-label small fw-semibold text-muted mb-1">{{ __('Sort by') }}</label>
                <select name="sort" class="form-select">
                    <option value="number" @selected(request('sort', 'number') === 'number')>{{ __('Area, account no') }}</option>
                    <option value="newest" @selected(request('sort') === 'newest')>{{ __('Newest first') }}</option>
                    <option value="member" @selected(request('sort') === 'member')>{{ __('Member name') }}</option>
                </select>
            </div>
            <div class="col-6 col-lg-auto d-flex gap-2">
                <button class="btn btn-primary"><i class="bi bi-funnel me-1"></i>{{ __('Filter') }}</button>
                @if ($hasFilters)
                    <a href="{{ route('accounts.index') }}" class="btn btn-outline-secondary">{{ __('Clear') }}</a>
                @endif
            </div>
        </form>
    </div>

    {{-- LIST --}}
    <div class="table-responsive">
        <table class="table acc-table align-middle mb-0">
            <thead>
                <tr>
                    <th class="ps-4">{{ __('Account No') }}</th>
                    <th>{{ __('Member') }}</th>
                    <th>{{ __('Holds') }}</th>
                    <th class="text-end">{{ __('Savings balance') }}</th>
                    <th class="text-end">{{ __('Loan outstanding') }}</th>
                    <th>{{ __('Opened') }}</th>
                    <th>{{ __('Status') }}</th>
                    <th class="pe-4"></th>
                </tr>
            </thead>
            <tbody>
                @forelse ($accounts as $account)
                    <tr>
                        <td class="ps-4">
                            <a href="{{ route('accounts.show', $account) }}" class="acc-no text-decoration-none">{{ $account->display_no }}</a>
                            <div class="text-muted small"><i class="bi bi-geo-alt me-1"></i>{{ $account->area?->name ?? __('No area') }}</div>
                        </td>
                        <td>
                            <a href="{{ route('members.show', $account->member_id) }}" class="fw-semibold text-dark text-decoration-none">{{ $account->member?->name }}</a>
                            @if ($account->member?->mobile)
                                <div class="text-muted small"><i class="bi bi-telephone me-1"></i>{{ $account->member->mobile }}</div>
                            @endif
                        </td>
                        <td>
                            @if ($account->active_savings_count)
                                <span class="badge bg-success-subtle text-success-emphasis rounded-pill">{{ __('Savings') }} × {{ $account->active_savings_count }}</span>
                            @endif
                            @if ($account->active_loans_count)
                                <span class="badge bg-warning-subtle text-warning-emphasis rounded-pill">{{ __('Loan') }}</span>
                            @endif
                            @if (! $account->active_savings_count && ! $account->active_loans_count)
                                <span class="text-muted small">—</span>
                            @endif
                        </td>
                        <td class="text-end fw-semibold">{{ $account->savings_balance ? '৳' . number_format($account->savings_balance, 2) : '—' }}</td>
                        <td class="text-end fw-semibold {{ $account->loan_outstanding > 0 ? 'text-danger' : '' }}">{{ $account->loan_outstanding ? '৳' . number_format($account->loan_outstanding, 2) : '—' }}</td>
                        <td class="text-muted small text-nowrap">{{ $account->opened_at?->format('d M Y') }}</td>
                        <td>
                            @if ($account->status === 'active')
                                <span class="badge bg-success-subtle text-success rounded-pill">{{ __('Active') }}</span>
                            @else
                                <span class="badge bg-secondary-subtle text-secondary rounded-pill">{{ __('Closed') }}</span>
                            @endif
                        </td>
                        <td class="pe-4 text-end text-nowrap">
                            <a href="{{ route('accounts.show', $account) }}" class="btn btn-sm btn-light rounded-pill px-3">{{ __('View') }}</a>
                            <a href="{{ route('members.statement', ['member' => $account->member_id, 'account' => $account->id]) }}" class="btn btn-sm btn-outline-secondary rounded-pill px-3" title="{{ __('Account Statement') }}"><i class="bi bi-file-text"></i></a>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="8" class="text-center text-muted py-5">
                            <i class="bi bi-journal-x fs-2 d-block mb-2"></i>{{ __('No accounts match these filters.') }}
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    @if ($accounts->hasPages())
        <div class="card-footer bg-white border-0 py-3">{{ $accounts->links() }}</div>
    @endif
</div>
@endsection
