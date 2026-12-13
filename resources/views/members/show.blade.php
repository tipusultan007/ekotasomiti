@extends('layouts.app')

@section('title', __('Member - :name', ['name' => $member->name]))

@push('styles')
<style>
    .member-hero-card {
        background: #ffffff;
        border-radius: 16px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 1px 3px rgba(0, 0, 0, 0.03);
    }
    .member-avatar-lg {
        width: 88px;
        height: 88px;
        border-radius: 20px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: 700;
        font-size: 2.2rem;
        background: linear-gradient(135deg, #3b82f6 0%, #1d4ed8 100%);
        color: #ffffff;
        flex-shrink: 0;
        box-shadow: 0 4px 14px rgba(37, 99, 235, 0.22);
        overflow: hidden;
    }
    .member-avatar-lg img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }
    .member-stat-box {
        background: #ffffff;
        border-radius: 12px;
        padding: 14px 16px;
        border: 1px solid #e2e8f0;
        box-shadow: 0 1px 2px rgba(0, 0, 0, 0.02);
        height: 100%;
        transition: transform 0.15s ease, box-shadow 0.15s ease;
    }
    .member-stat-box:hover {
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
    }
    .info-label {
        font-size: 0.76rem;
        font-weight: 600;
        text-transform: uppercase;
        letter-spacing: 0.03em;
        color: #64748b;
        margin-bottom: 2px;
    }
    .info-value {
        font-size: 0.88rem;
        font-weight: 600;
        color: #1e293b;
    }
    .info-list-row {
        padding: 9px 0;
        border-bottom: 1px dashed #e2e8f0;
        display: flex;
        justify-content: space-between;
        align-items: center;
        font-size: 0.85rem;
    }
    .info-list-row:last-child {
        border-bottom: none;
    }
    .member-nav-pills .nav-link {
        font-weight: 600;
        font-size: 0.86rem;
        color: #64748b;
        padding: 9px 16px;
        border-radius: 10px;
        display: inline-flex;
        align-items: center;
        gap: 6px;
        transition: all 0.15s ease;
    }
    .member-nav-pills .nav-link:hover {
        background: #f1f5f9;
        color: #1e293b;
    }
    .member-nav-pills .nav-link.active {
        background: #2563eb;
        color: #ffffff;
        box-shadow: 0 4px 12px rgba(37, 99, 235, 0.25);
    }
    .member-nav-pills .nav-link.active .badge {
        background: rgba(255, 255, 255, 0.25) !important;
        color: #ffffff !important;
    }
    .nominee-card {
        background: #ffffff;
        border-radius: 12px;
        border: 1px solid #e2e8f0;
        padding: 16px;
        transition: box-shadow 0.15s ease;
    }
    .nominee-card:hover {
        box-shadow: 0 4px 14px rgba(0, 0, 0, 0.05);
    }
</style>
@endpush

@section('content')

{{-- Breadcrumbs & Top Navigation --}}
<div class="d-flex justify-content-between align-items-center mb-3">
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb mb-0 small">
            <li class="breadcrumb-item"><a href="{{ route('dashboard') }}" class="text-decoration-none text-muted">{{ __('Dashboard') }}</a></li>
            <li class="breadcrumb-item"><a href="{{ route('members.index') }}" class="text-decoration-none text-muted">{{ __('Members') }}</a></li>
            <li class="breadcrumb-item active text-dark fw-semibold" aria-current="page">{{ $member->name }}</li>
        </ol>
    </nav>
    <a href="{{ route('members.index') }}" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
        <i class="bi bi-arrow-left me-1"></i>{{ __('Back to Members') }}
    </a>
</div>

{{-- Hero Profile Banner Card --}}
<div class="member-hero-card p-4 mb-4">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-start align-items-lg-center gap-3">
        <div class="d-flex align-items-center gap-3">
            <div class="member-avatar-lg">
                @if ($member->photo_path)
                    <img src="{{ asset('storage/' . $member->photo_path) }}" alt="{{ $member->name }}">
                @else
                    {{ strtoupper(substr($member->name, 0, 1)) }}
                @endif
            </div>
            <div>
                <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                    <h4 class="mb-0 fw-bold text-dark">{{ $member->name }}</h4>
                    <span class="badge bg-light text-primary border font-monospace px-2 py-1">
                        {{ __('A/C') }} {{ $member->account_numbers ?: '—' }}
                    </span>
                    <span class="badge {{ match($member->status) { 'active' => 'bg-success-subtle text-success', 'inactive' => 'bg-secondary-subtle text-secondary', 'suspended' => 'bg-warning-subtle text-warning', 'closed' => 'bg-danger-subtle text-danger' } }} rounded-pill px-2.5 py-1">
                        ● {{ __(ucfirst($member->status)) }}
                    </span>
                </div>
                @if ($member->name_bn)
                    <div class="text-secondary small mb-2">{{ $member->name_bn }}</div>
                @endif
                <div class="d-flex flex-wrap gap-2 align-items-center text-muted small" style="font-size: 0.82rem;">
                    @if ($member->mobile)
                        <a href="tel:{{ $member->mobile }}" class="badge bg-light text-dark text-decoration-none border px-2 py-1">
                            <i class="bi bi-telephone me-1 text-success"></i>{{ $member->mobile }}
                        </a>
                    @endif
                    @if ($member->area)
                        <span class="badge bg-light text-secondary border px-2 py-1">
                            <i class="bi bi-geo-alt me-1 text-info"></i>{{ $member->area->name }}
                        </span>
                    @endif
                    @if ($member->fieldOfficer)
                        <span class="badge bg-light text-secondary border px-2 py-1">
                            <i class="bi bi-person-badge me-1 text-primary"></i>{{ $member->fieldOfficer->name }}
                        </span>
                    @endif
                    @if ($member->membership_date)
                        <span class="badge bg-light text-muted border px-2 py-1">
                            <i class="bi bi-calendar-check me-1"></i>{{ __('Member Since') }}: {{ $member->membership_date->format('d M Y') }}
                        </span>
                    @endif
                </div>
            </div>
        </div>

        {{-- Action Buttons Strip --}}
        <div class="d-flex flex-wrap gap-2">
            <a href="{{ route('members.statement', $member) }}" class="btn btn-outline-info btn-sm rounded-pill px-3 fw-semibold">
                <i class="bi bi-file-earmark-text me-1"></i>{{ __('Statement') }}
            </a>
            <a href="{{ route('savings.accounts.create', ['member_id' => $member->id]) }}" class="btn btn-outline-success btn-sm rounded-pill px-3 fw-semibold">
                <i class="bi bi-wallet-plus me-1"></i>{{ __('Open Account') }}
            </a>
            <a href="{{ route('loans.applications.create', ['member_id' => $member->id]) }}" class="btn btn-outline-danger btn-sm rounded-pill px-3 fw-semibold">
                <i class="bi bi-cash-stack me-1"></i>{{ __('Apply Loan') }}
            </a>
            @can('update', $member)
                <a href="{{ route('members.edit', $member) }}" class="btn btn-primary btn-sm rounded-pill px-3 fw-semibold">
                    <i class="bi bi-pencil-square me-1"></i>{{ __('Edit Profile') }}
                </a>
            @endcan
        </div>
    </div>
</div>

{{-- Top Financial Metric Cards --}}
@php
    $totalSavings = (float) $member->savingsAccounts->sum('current_balance');
    $activeLoans = $member->loans->whereIn('status', ['disbursed', 'active', 'overdue']);
    $loanOutstanding = (float) $activeLoans->sum('outstanding');
    $totalDisbursed = (float) $member->loans->sum('principal_amount');
@endphp
<div class="row g-3 mb-4">
    <div class="col-6 col-lg-3">
        <div class="member-stat-box border-start border-4 border-success">
            <div class="d-flex justify-content-between align-items-center mb-1">
                <span class="text-muted small fw-semibold text-uppercase">{{ __('Total Savings') }}</span>
                <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1"><i class="bi bi-wallet2"></i></span>
            </div>
            <div class="fs-4 fw-bold text-success">৳{{ number_format($totalSavings, 2) }}</div>
            <div class="text-muted small" style="font-size: 0.75rem;">
                {{ $member->savingsAccounts->where('status', 'active')->count() }} {{ __('active account(s)') }}
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="member-stat-box border-start border-4 border-danger">
            <div class="d-flex justify-content-between align-items-center mb-1">
                <span class="text-muted small fw-semibold text-uppercase">{{ __('Loan Outstanding') }}</span>
                <span class="badge bg-danger-subtle text-danger rounded-pill px-2 py-1"><i class="bi bi-cash-coin"></i></span>
            </div>
            <div class="fs-4 fw-bold {{ $loanOutstanding > 0 ? 'text-danger' : 'text-dark' }}">৳{{ number_format($loanOutstanding, 2) }}</div>
            <div class="text-muted small" style="font-size: 0.75rem;">
                {{ $activeLoans->count() }} {{ __('active loan(s)') }}
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="member-stat-box border-start border-4 border-primary">
            <div class="d-flex justify-content-between align-items-center mb-1">
                <span class="text-muted small fw-semibold text-uppercase">{{ __('Loans Disbursed') }}</span>
                <span class="badge bg-primary-subtle text-primary rounded-pill px-2 py-1"><i class="bi bi-arrow-up-right-circle"></i></span>
            </div>
            <div class="fs-4 fw-bold text-primary">৳{{ number_format($totalDisbursed, 2) }}</div>
            <div class="text-muted small" style="font-size: 0.75rem;">
                {{ $member->loans->count() }} {{ __('total loan(s)') }}
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="member-stat-box border-start border-4 border-info">
            <div class="d-flex justify-content-between align-items-center mb-1">
                <span class="text-muted small fw-semibold text-uppercase">{{ __('Nominees & KYC') }}</span>
                <span class="badge bg-info-subtle text-info rounded-pill px-2 py-1"><i class="bi bi-file-earmark-check"></i></span>
            </div>
            <div class="fs-4 fw-bold text-dark">{{ $member->nominees->count() }} <span class="fs-6 fw-normal text-muted">/ {{ $member->documents->count() }} {{ __('docs') }}</span></div>
            <div class="text-muted small" style="font-size: 0.75rem;">
                {{ $member->nominees->sum('percentage') }}% {{ __('assigned') }}
            </div>
        </div>
    </div>
</div>

<div class="row g-4">
    {{-- Left Column: Identity & Personal Details Card (1/3) --}}
    <div class="col-lg-4">
        {{-- Profile Details Card --}}
        <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important;">
            <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                <h6 class="mb-0 fw-bold text-dark d-flex align-items-center gap-2">
                    <i class="bi bi-person-lines-fill text-primary"></i>
                    <span>{{ __('Personal & KYC Details') }}</span>
                </h6>
            </div>
            <div class="card-body p-3">
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Account No') }}</span>
                    <span class="fw-bold font-monospace text-end">
                        @forelse ($member->accounts->sortBy('account_no') as $memberAccount)
                            <a href="{{ route('accounts.show', $memberAccount) }}" class="text-decoration-none {{ $memberAccount->status === 'closed' ? 'text-muted text-decoration-line-through' : '' }}" title="{{ $memberAccount->area?->name }}">{{ $memberAccount->display_no }}</a>@unless ($loop->last), @endunless
                        @empty
                            —
                        @endforelse
                    </span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Mobile Number') }}</span>
                    <span class="fw-semibold">{{ $member->mobile ?: '—' }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('NID / Smart Card') }}</span>
                    <span class="fw-bold font-monospace text-dark">{{ $member->nid ?: '—' }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Date of Birth') }}</span>
                    <span>
                        @if ($member->dob)
                            {{ $member->dob->format('d-m-Y') }}
                            <small class="text-muted">({{ $member->dob->age }} {{ __('yrs') }})</small>
                        @else
                            —
                        @endif
                    </span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Gender') }}</span>
                    <span>{{ __(ucfirst($member->gender ?? '—')) }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Occupation') }}</span>
                    <span>{{ $member->occupation ?: '—' }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Father / Husband') }}</span>
                    <span class="fw-semibold">{{ $member->father_husband_name ?: '—' }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Mother\'s Name') }}</span>
                    <span class="fw-semibold">{{ $member->mother_name ?: '—' }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Assigned Area') }}</span>
                    <span class="badge bg-light text-dark border">{{ $member->area?->name ?: '—' }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Field Officer') }}</span>
                    <span class="fw-semibold text-primary">{{ $member->fieldOfficer?->name ?: '—' }}</span>
                </div>
                <div class="info-list-row">
                    <span class="text-muted">{{ __('Membership Date') }}</span>
                    <span>{{ $member->membership_date?->format('d-m-Y') ?: '—' }}</span>
                </div>

                {{-- Address Box --}}
                <div class="mt-3 p-3 bg-light rounded-3 border">
                    <div class="info-label mb-1"><i class="bi bi-geo-alt me-1 text-danger"></i>{{ __('Address') }}</div>
                    <div class="small text-dark">{{ $member->address ?: __('No address registered') }}</div>
                </div>

                @if ($member->notes)
                    <div class="mt-3 p-3 bg-light rounded-3 border">
                        <div class="info-label mb-1"><i class="bi bi-sticky me-1 text-warning"></i>{{ __('Notes') }}</div>
                        <div class="small text-secondary">{{ $member->notes }}</div>
                    </div>
                @endif
            </div>
        </div>

        {{-- Quick Operational Shortcuts --}}
        <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important;">
            <div class="card-header bg-white py-3 border-bottom">
                <h6 class="mb-0 fw-bold text-dark d-flex align-items-center gap-2">
                    <i class="bi bi-lightning-charge text-warning"></i>
                    <span>{{ __('Quick Actions') }}</span>
                </h6>
            </div>
            <div class="card-body p-3 d-flex flex-column gap-2">
                <a href="{{ route('collection.savings.sheet', 'daily') }}?account_id={{ $member->savingsAccounts->first()?->id }}" class="btn btn-outline-primary btn-sm text-start py-2 d-flex align-items-center justify-content-between">
                    <span><i class="bi bi-wallet2 me-2"></i>{{ __('Collect Savings Deposit') }}</span>
                    <i class="bi bi-chevron-right text-muted small"></i>
                </a>
                <a href="{{ route('collection.loans.sheet', 'daily') }}?loan_id={{ $member->loans->first()?->id }}" class="btn btn-outline-success btn-sm text-start py-2 d-flex align-items-center justify-content-between">
                    <span><i class="bi bi-cash-coin me-2"></i>{{ __('Collect Loan Repayment') }}</span>
                    <i class="bi bi-chevron-right text-muted small"></i>
                </a>
                <a href="{{ route('members.statement', $member) }}" class="btn btn-outline-secondary btn-sm text-start py-2 d-flex align-items-center justify-content-between">
                    <span><i class="bi bi-printer me-2"></i>{{ __('Print Full Statement') }}</span>
                    <i class="bi bi-chevron-right text-muted small"></i>
                </a>
            </div>
        </div>
    </div>

    {{-- Right Column: Reorganized Content Tabs (2/3) --}}
    <div class="col-lg-8">
        {{-- Navigation Tabs --}}
        <ul class="nav nav-pills member-nav-pills gap-2 mb-3 bg-white p-2 rounded-3 shadow-sm border" id="memberTab" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active" id="savings-tab" data-bs-toggle="tab" data-bs-target="#savings-tab-pane" type="button" role="tab" aria-selected="true">
                    <i class="bi bi-wallet2"></i>
                    <span>{{ __('Savings Accounts') }}</span>
                    <span class="badge bg-light text-dark border ms-1">{{ $member->savingsAccounts->count() }}</span>
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="loans-tab" data-bs-toggle="tab" data-bs-target="#loans-tab-pane" type="button" role="tab" aria-selected="false">
                    <i class="bi bi-cash-coin"></i>
                    <span>{{ __('Loans') }}</span>
                    <span class="badge bg-light text-dark border ms-1">{{ $member->loans->count() }}</span>
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="nominees-tab" data-bs-toggle="tab" data-bs-target="#nominees-tab-pane" type="button" role="tab" aria-selected="false">
                    <i class="bi bi-people"></i>
                    <span>{{ __('Nominees') }}</span>
                    <span class="badge bg-light text-dark border ms-1">{{ $member->nominees->count() }}</span>
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="docs-tab" data-bs-toggle="tab" data-bs-target="#docs-tab-pane" type="button" role="tab" aria-selected="false">
                    <i class="bi bi-folder2-open"></i>
                    <span>{{ __('Documents') }}</span>
                    <span class="badge bg-light text-dark border ms-1">{{ $member->documents->count() }}</span>
                </button>
            </li>
            @if ($member->loanApplications->isNotEmpty())
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="apps-tab" data-bs-toggle="tab" data-bs-target="#apps-tab-pane" type="button" role="tab" aria-selected="false">
                        <i class="bi bi-file-earmark-text"></i>
                        <span>{{ __('Applications') }}</span>
                        <span class="badge bg-light text-dark border ms-1">{{ $member->loanApplications->count() }}</span>
                    </button>
                </li>
            @endif
        </ul>

        {{-- Tab Content Panes --}}
        <div class="tab-content" id="memberTabContent">

            {{-- 1. SAVINGS ACCOUNTS TAB --}}
            <div class="tab-pane fade show active" id="savings-tab-pane" role="tabpanel" aria-labelledby="savings-tab" tabindex="0">
                <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important; overflow: hidden;">
                    <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                        <div class="d-flex align-items-center gap-2">
                            <i class="bi bi-wallet2 text-success fs-5"></i>
                            <h6 class="mb-0 fw-bold text-dark">{{ __('Savings Accounts') }}</h6>
                        </div>
                        <a href="{{ route('savings.accounts.create', ['member_id' => $member->id]) }}" class="btn btn-sm btn-primary rounded-pill px-3">
                            <i class="bi bi-plus-lg me-1"></i>{{ __('Open Account') }}
                        </a>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr class="small text-secondary">
                                        <th>{{ __('Account No') }}</th>
                                        <th>{{ __('Program / Scheme') }}</th>
                                        <th>{{ __('Opening Date') }}</th>
                                        <th class="text-end">{{ __('Expected Deposit') }}</th>
                                        <th class="text-end">{{ __('Current Balance') }}</th>
                                        <th class="text-center">{{ __('Status') }}</th>
                                        <th class="text-end">{{ __('Action') }}</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    @forelse ($member->savingsAccounts as $account)
                                        <tr>
                                            <td>
                                                <a href="{{ route('savings.accounts.transactions', $account) }}" class="fw-bold font-monospace text-primary text-decoration-none">
                                                    {{ $account->account_no }}
                                                </a>
                                            </td>
                                            <td>
                                                <span class="badge bg-light text-dark border">
                                                    {{ $account->program->name }}
                                                </span>
                                                <span class="badge bg-secondary-subtle text-secondary small ms-1">
                                                    {{ __(ucfirst($account->program->frequency)) }}
                                                </span>
                                            </td>
                                            <td class="small">{{ $account->opening_date?->format('d-m-Y') }}</td>
                                            <td class="text-end small">৳{{ number_format($account->expected_deposit ?? 0, 2) }}</td>
                                            <td class="text-end fw-bold text-success fs-6">
                                                ৳{{ number_format($account->current_balance, 2) }}
                                            </td>
                                            <td class="text-center">
                                                <span class="badge {{ $account->status === 'active' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary' }} px-2 py-1 rounded-pill">
                                                    {{ __(ucfirst($account->status)) }}
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <a href="{{ route('savings.accounts.transactions', $account) }}" class="btn btn-sm btn-outline-primary rounded-pill px-2 py-1" title="{{ __('View Transactions') }}">
                                                    <i class="bi bi-receipt me-1"></i>{{ __('Ledger') }}
                                                </a>
                                            </td>
                                        </tr>
                                    @empty
                                        <tr>
                                            <td colspan="7" class="text-center text-muted py-5">
                                                <i class="bi bi-wallet2 fs-2 text-muted opacity-50 mb-2 d-block"></i>
                                                <div class="fw-semibold">{{ __('No savings accounts found.') }}</div>
                                                <p class="small text-muted mb-3">{{ __('Open a daily, weekly, or monthly savings account for this member.') }}</p>
                                                <a href="{{ route('savings.accounts.create', ['member_id' => $member->id]) }}" class="btn btn-sm btn-primary rounded-pill px-3">
                                                    <i class="bi bi-plus-lg me-1"></i>{{ __('Open First Account') }}
                                                </a>
                                            </td>
                                        </tr>
                                    @endforelse
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            {{-- 2. LOANS TAB --}}
            <div class="tab-pane fade" id="loans-tab-pane" role="tabpanel" aria-labelledby="loans-tab" tabindex="0">
                <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important; overflow: hidden;">
                    <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                        <div class="d-flex align-items-center gap-2">
                            <i class="bi bi-cash-coin text-danger fs-5"></i>
                            <h6 class="mb-0 fw-bold text-dark">{{ __('Loan Accounts') }}</h6>
                        </div>
                        <a href="{{ route('loans.applications.create', ['member_id' => $member->id]) }}" class="btn btn-sm btn-danger rounded-pill px-3">
                            <i class="bi bi-plus-lg me-1"></i>{{ __('Apply Loan') }}
                        </a>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr class="small text-secondary">
                                        <th>{{ __('Account No') }}</th>
                                        <th>{{ __('Product') }}</th>
                                        <th>{{ __('Disbursement') }}</th>
                                        <th class="text-end">{{ __('Principal') }}</th>
                                        <th class="text-end">{{ __('Outstanding') }}</th>
                                        <th class="text-center">{{ __('Status') }}</th>
                                        <th class="text-end">{{ __('Action') }}</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    @forelse ($member->loans as $loan)
                                        <tr>
                                            <td>
                                                <a href="{{ route('loans.show', $loan) }}" class="fw-bold font-monospace text-primary text-decoration-none">
                                                    {{ $loan->account_no }}
                                                </a>
                                            </td>
                                            <td>
                                                <span class="badge bg-light text-dark border">{{ $loan->product?->name }}</span>
                                                <span class="badge bg-secondary-subtle text-secondary small ms-1">{{ __(ucfirst($loan->frequency)) }}</span>
                                            </td>
                                            <td class="small">{{ $loan->disbursement_date?->format('d-m-Y') ?? '—' }}</td>
                                            <td class="text-end small">৳{{ number_format($loan->principal_amount, 2) }}</td>
                                            <td class="text-end fw-bold {{ $loan->outstanding > 0 ? 'text-danger' : 'text-success' }} fs-6">
                                                ৳{{ number_format($loan->outstanding, 2) }}
                                            </td>
                                            <td class="text-center">
                                                <span class="badge bg-{{ match($loan->status) { 'completed', 'paid' => 'success-subtle text-success', 'overdue' => 'danger-subtle text-danger', 'active', 'disbursed' => 'info-subtle text-info', default => 'secondary-subtle text-secondary' } }} px-2 py-1 rounded-pill">
                                                    {{ __(ucfirst($loan->status)) }}
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <a href="{{ route('loans.show', $loan) }}" class="btn btn-sm btn-outline-primary rounded-pill px-2 py-1" title="{{ __('View Loan Details') }}">
                                                    <i class="bi bi-eye me-1"></i>{{ __('Details') }}
                                                </a>
                                            </td>
                                        </tr>
                                    @empty
                                        <tr>
                                            <td colspan="7" class="text-center text-muted py-5">
                                                <i class="bi bi-cash-coin fs-2 text-muted opacity-50 mb-2 d-block"></i>
                                                <div class="fw-semibold">{{ __('No loan accounts found.') }}</div>
                                                <p class="small text-muted mb-3">{{ __('Member currently has no active or past loans.') }}</p>
                                                <a href="{{ route('loans.applications.create', ['member_id' => $member->id]) }}" class="btn btn-sm btn-danger rounded-pill px-3">
                                                    <i class="bi bi-plus-lg me-1"></i>{{ __('Apply for Loan') }}
                                                </a>
                                            </td>
                                        </tr>
                                    @endforelse
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            {{-- 3. NOMINEES TAB --}}
            <div class="tab-pane fade" id="nominees-tab-pane" role="tabpanel" aria-labelledby="nominees-tab" tabindex="0">
                <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important; overflow: hidden;">
                    <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                        <div class="d-flex align-items-center gap-2">
                            <i class="bi bi-people text-info fs-5"></i>
                            <h6 class="mb-0 fw-bold text-dark">{{ __('Nominee Information') }}</h6>
                        </div>
                        @can('update', $member)
                            <button type="button" class="btn btn-sm btn-primary rounded-pill px-3" data-bs-toggle="modal" data-bs-target="#addNomineeModal">
                                <i class="bi bi-person-plus me-1"></i>{{ __('Add Nominee') }}
                            </button>
                        @endcan
                    </div>
                    <div class="card-body p-3">
                        @if ($member->nominees->isNotEmpty())
                            <div class="row g-3">
                                @foreach ($member->nominees as $nominee)
                                    <div class="col-md-6">
                                        <div class="nominee-card">
                                            <div class="d-flex justify-content-between align-items-start mb-2">
                                                <div>
                                                    <h6 class="fw-bold text-dark mb-0">{{ $nominee->name }}</h6>
                                                    <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded-pill small mt-1">
                                                        {{ $nominee->relationship ?: __('Nominee') }}
                                                    </span>
                                                </div>
                                                <div class="text-end">
                                                    <span class="badge bg-success-subtle text-success fs-6 fw-bold px-2 py-1 rounded-pill">
                                                        {{ $nominee->percentage !== null ? $nominee->percentage . '%' : '100%' }}
                                                    </span>
                                                    <div class="text-muted" style="font-size: 0.72rem;">{{ __('Share') }}</div>
                                                </div>
                                            </div>

                                            <div class="small text-muted mt-3 pt-2 border-top">
                                                <div class="d-flex justify-content-between py-1">
                                                    <span>{{ __('NID No') }}:</span>
                                                    <strong class="text-dark font-monospace">{{ $nominee->nid ?: '—' }}</strong>
                                                </div>
                                                <div class="d-flex justify-content-between py-1">
                                                    <span>{{ __('Mobile') }}:</span>
                                                    <strong class="text-dark">{{ $nominee->mobile ?: '—' }}</strong>
                                                </div>
                                            </div>

                                            @can('update', $member)
                                                <div class="text-end mt-2 pt-2 border-top">
                                                    <form action="{{ route('members.nominees.destroy', $nominee) }}" method="POST" class="d-inline" data-confirm="{{ __('Delete nominee :name?', ['name' => $nominee->name]) }}">
                                                        @csrf @method('DELETE')
                                                        <button class="btn btn-sm btn-outline-danger rounded-pill px-2.5 py-1">
                                                            <i class="bi bi-trash me-1"></i>{{ __('Delete') }}
                                                        </button>
                                                    </form>
                                                </div>
                                            @endcan
                                        </div>
                                    </div>
                                @endforeach
                            </div>
                        @else
                            <div class="text-center text-muted py-5">
                                <i class="bi bi-people fs-2 text-muted opacity-50 mb-2 d-block"></i>
                                <div class="fw-semibold">{{ __('No nominees added yet.') }}</div>
                                <p class="small text-muted mb-3">{{ __('Add beneficiaries who receive account balances in case of unforeseen events.') }}</p>
                                @can('update', $member)
                                    <button type="button" class="btn btn-sm btn-primary rounded-pill px-3" data-bs-toggle="modal" data-bs-target="#addNomineeModal">
                                        <i class="bi bi-plus-lg me-1"></i>{{ __('Add First Nominee') }}
                                    </button>
                                @endcan
                            </div>
                        @endif
                    </div>
                </div>
            </div>

            {{-- 4. DOCUMENTS & KYC TAB --}}
            <div class="tab-pane fade" id="docs-tab-pane" role="tabpanel" aria-labelledby="docs-tab" tabindex="0">
                {{-- Upload Document Form Card --}}
                @can('update', $member)
                    <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important;">
                        <div class="card-header bg-white py-3 border-bottom">
                            <h6 class="mb-0 fw-bold text-dark d-flex align-items-center gap-2">
                                <i class="bi bi-cloud-arrow-up text-primary"></i>
                                <span>{{ __('Upload New Document') }}</span>
                            </h6>
                        </div>
                        <div class="card-body p-3">
                            <form method="POST" action="{{ route('members.documents.store', $member) }}" enctype="multipart/form-data" class="row g-2 align-items-end">
                                @csrf
                                <div class="col-md-3">
                                    <label class="form-label small fw-semibold text-secondary mb-1">{{ __('Document Type') }}</label>
                                    <select name="type" class="form-select form-select-sm" required>
                                        <option value="nid">{{ __('NID / Smart Card') }}</option>
                                        <option value="photo">{{ __('Passport Photo') }}</option>
                                        <option value="signature">{{ __('Signature Specimen') }}</option>
                                        <option value="other">{{ __('Other Document') }}</option>
                                    </select>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label small fw-semibold text-secondary mb-1">{{ __('Document Title') }}</label>
                                    <input type="text" name="title" class="form-control form-control-sm" placeholder="{{ __('e.g. Front & Back NID Card') }}" required>
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label small fw-semibold text-secondary mb-1">{{ __('Choose File') }}</label>
                                    <input type="file" name="file" class="form-control form-control-sm" required>
                                </div>
                                <div class="col-md-2">
                                    <button class="btn btn-primary btn-sm w-100 fw-semibold">
                                        <i class="bi bi-upload me-1"></i>{{ __('Upload') }}
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                @endcan

                {{-- Documents Table --}}
                <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important; overflow: hidden;">
                    <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                        <div class="d-flex align-items-center gap-2">
                            <i class="bi bi-folder2-open text-primary fs-5"></i>
                            <h6 class="mb-0 fw-bold text-dark">{{ __('Uploaded Member Documents') }}</h6>
                        </div>
                        <span class="badge bg-light text-dark border px-2 py-1">{{ $member->documents->count() }} {{ __('Files') }}</span>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr class="small text-secondary">
                                        <th>{{ __('Type') }}</th>
                                        <th>{{ __('Title') }}</th>
                                        <th>{{ __('File / Preview') }}</th>
                                        <th class="text-end">{{ __('Action') }}</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    @forelse ($member->documents as $document)
                                        <tr>
                                            <td>
                                                <span class="badge bg-primary-subtle text-primary border border-primary-subtle px-2 py-1">
                                                    {{ __(ucfirst($document->type)) }}
                                                </span>
                                            </td>
                                            <td class="fw-semibold text-dark">{{ $document->title }}</td>
                                            <td>
                                                <a href="{{ asset('storage/' . $document->file_path) }}" target="_blank" class="btn btn-sm btn-light border rounded-pill px-3">
                                                    <i class="bi bi-box-arrow-up-right me-1 text-primary"></i>{{ __('Open File') }}
                                                </a>
                                            </td>
                                            <td class="text-end">
                                                @can('update', $member)
                                                    <form action="{{ route('members.documents.destroy', $document) }}" method="POST" class="d-inline" data-confirm="{{ __('Delete this document permanently?') }}">
                                                        @csrf @method('DELETE')
                                                        <button class="btn btn-sm btn-outline-danger rounded-pill px-2.5 py-1">
                                                            <i class="bi bi-trash"></i>
                                                        </button>
                                                    </form>
                                                @endcan
                                            </td>
                                        </tr>
                                    @empty
                                        <tr>
                                            <td colspan="4" class="text-center text-muted py-5">
                                                <i class="bi bi-file-earmark-x fs-2 text-muted opacity-50 mb-2 d-block"></i>
                                                <div class="fw-semibold">{{ __('No documents uploaded yet.') }}</div>
                                                <p class="small text-muted mb-0">{{ __('Upload NID card scans, signature specimens, or KYC verification papers above.') }}</p>
                                            </td>
                                        </tr>
                                    @endforelse
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            {{-- 5. LOAN APPLICATIONS TAB (IF ANY) --}}
            @if ($member->loanApplications->isNotEmpty())
                <div class="tab-pane fade" id="apps-tab-pane" role="tabpanel" aria-labelledby="apps-tab" tabindex="0">
                    <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important; overflow: hidden;">
                        <div class="card-header bg-white py-3 border-bottom">
                            <h6 class="mb-0 fw-bold text-dark d-flex align-items-center gap-2">
                                <i class="bi bi-file-earmark-text text-primary"></i>
                                <span>{{ __('Loan Applications') }}</span>
                            </h6>
                        </div>
                        <div class="card-body p-0">
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr class="small text-secondary">
                                            <th>{{ __('Application No') }}</th>
                                            <th>{{ __('Product') }}</th>
                                            <th class="text-end">{{ __('Applied Amount') }}</th>
                                            <th>{{ __('Date') }}</th>
                                            <th class="text-center">{{ __('Status') }}</th>
                                            <th class="text-end">{{ __('Action') }}</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        @foreach ($member->loanApplications as $app)
                                            <tr>
                                                <td class="fw-bold font-monospace">{{ $app->application_no }}</td>
                                                <td>{{ $app->product?->name }}</td>
                                                <td class="text-end fw-semibold">৳{{ number_format($app->applied_amount, 2) }}</td>
                                                <td class="small">{{ $app->created_at->format('d-m-Y') }}</td>
                                                <td class="text-center">
                                                    <span class="badge bg-{{ match($app->status) { 'approved' => 'success-subtle text-success', 'rejected' => 'danger-subtle text-danger', 'disbursed' => 'info-subtle text-info', default => 'warning-subtle text-warning' } }} rounded-pill px-2.5 py-1">
                                                        {{ __(ucfirst($app->status)) }}
                                                    </span>
                                                </td>
                                                <td class="text-end">
                                                    <a href="{{ route('loans.applications.show', $app) }}" class="btn btn-sm btn-outline-primary rounded-pill px-2 py-1">
                                                        {{ __('View') }}
                                                    </a>
                                                </td>
                                            </tr>
                                        @endforeach
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            @endif

        </div>
    </div>
</div>

{{-- Add Nominee Modal --}}
@can('update', $member)
<div class="modal fade" id="addNomineeModal" tabindex="-1" aria-labelledby="addNomineeModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg" style="border-radius: 16px; overflow: hidden;">
            <form action="{{ route('members.nominees.store', $member) }}" method="POST">
                @csrf
                <div class="modal-header border-bottom py-3 px-4 bg-white">
                    <div class="d-flex align-items-center gap-2">
                        <div class="p-2 rounded-circle bg-primary-subtle text-primary d-flex align-items-center justify-content-center" style="width: 36px; height: 36px;">
                            <i class="bi bi-person-plus-fill"></i>
                        </div>
                        <h5 class="modal-title fw-bold text-dark mb-0" id="addNomineeModalLabel">{{ __('Add Nominee') }}</h5>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label fw-semibold small text-dark">{{ __('Nominee Full Name') }} <span class="text-danger">*</span></label>
                        <input type="text" name="name" class="form-control" required placeholder="{{ __('e.g. Md. Mostafa Kamal') }}">
                    </div>
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('Relationship') }}</label>
                            <input type="text" name="relationship" class="form-control" placeholder="{{ __('e.g. Spouse, Son, Mother') }}">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('Share Percentage') }} (%)</label>
                            <input type="number" step="0.01" min="1" max="100" name="percentage" class="form-control" placeholder="100" value="100">
                        </div>
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('NID / Smart Card') }}</label>
                            <input type="text" name="nid" class="form-control" placeholder="{{ __('NID number') }}">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('Mobile Number') }}</label>
                            <input type="text" name="mobile" class="form-control" placeholder="{{ __('017XXXXXXXX') }}">
                        </div>
                    </div>
                </div>
                <div class="modal-footer border-top py-2 px-4 bg-light">
                    <button type="button" class="btn btn-secondary btn-sm rounded-pill px-3" data-bs-dismiss="modal">{{ __('Cancel') }}</button>
                    <button type="submit" class="btn btn-primary btn-sm rounded-pill px-4">
                        <i class="bi bi-check-lg me-1"></i>{{ __('Save Nominee') }}
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
@endcan

@endsection
