@extends('layouts.app')

@section('title', __('Savings Collection List'))

@section('content')
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
    <div>
        <h4 class="mb-1 fw-bold text-dark d-flex align-items-center gap-2">
            <span class="p-2 rounded-3 bg-primary-subtle text-primary d-inline-flex align-items-center justify-content-center" style="width: 36px; height: 36px;">
                <i class="bi bi-piggy-bank-fill fs-5"></i>
            </span>
            <span>{{ __('Savings Collection List') }}</span>
        </h4>
        <div class="text-muted small">{{ __('All member savings deposit entries with frequency breakdown, search filters, and receipt management') }}</div>
    </div>
    <div class="d-flex align-items-center gap-2 flex-wrap">
        <a href="{{ route('collection.savings.sheet', in_array($frequency, ['daily', 'weekly', 'monthly']) ? $frequency : 'daily') }}" class="btn btn-outline-primary btn-sm rounded-pill px-3 fw-semibold">
            <i class="bi bi-calendar3 me-1"></i>{{ __('Collection Sheet') }}
        </a>
        <button type="button" class="btn btn-success btn-sm rounded-pill px-3 fw-semibold shadow-sm" data-bs-toggle="modal" data-bs-target="#newDepositModal">
            <i class="bi bi-plus-circle me-1"></i>{{ __('Record Deposit') }}
        </button>
    </div>
</div>

{{-- FREQUENCY TABS --}}
@php
    $freqTabs = [
        'daily' => ['label' => __('Daily Savings'), 'icon' => 'bi-calendar-day', 'color' => 'primary'],
        'weekly' => ['label' => __('Weekly Savings'), 'icon' => 'bi-calendar-week', 'color' => 'success'],
        'monthly' => ['label' => __('Monthly Savings'), 'icon' => 'bi-calendar-month', 'color' => 'info'],
        'all' => ['label' => __('All Collections'), 'icon' => 'bi-grid-fill', 'color' => 'dark'],
    ];
@endphp
<ul class="nav nav-pills mb-3 gap-2 bg-white p-2 rounded-3 shadow-sm border">
    @foreach ($freqTabs as $fKey => $fData)
        @php
            $queryPreserved = request()->except(['page', 'tab', 'frequency']);
            $queryPreserved['frequency'] = $fKey;
        @endphp
        <li class="nav-item">
            <a class="nav-link rounded-pill px-3 py-1.5 fw-semibold {{ $frequency === $fKey ? 'active' : 'text-secondary' }}" 
               href="{{ route('collection.savings.list', $queryPreserved) }}">
                <i class="bi {{ $fData['icon'] }} me-1"></i>{{ $fData['label'] }}
            </a>
        </li>
    @endforeach
</ul>

{{-- SUMMARY KPI CARDS --}}
<div class="row g-3 mb-4">
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #16a34a !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Total Collected') }}</span>
                    <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1"><i class="bi bi-cash-stack"></i></span>
                </div>
                <div class="fs-4 fw-bold text-success">৳{{ number_format($totalCollected, 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Gross member payments') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #2563eb !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Net Savings Added') }}</span>
                    <span class="badge bg-primary-subtle text-primary rounded-pill px-2 py-1"><i class="bi bi-wallet2"></i></span>
                </div>
                <div class="fs-4 fw-bold text-primary">৳{{ number_format($totalNetSavings, 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Credited to accounts') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #f59e0b !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Welfare Fund') }}</span>
                    <span class="badge bg-warning-subtle text-warning rounded-pill px-2 py-1"><i class="bi bi-heart-fill"></i></span>
                </div>
                <div class="fs-4 fw-bold text-warning">৳{{ number_format($totalFund, 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Deducted to funds') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #64748b !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Transactions') }}</span>
                    <span class="badge bg-secondary-subtle text-secondary rounded-pill px-2 py-1"><i class="bi bi-receipt"></i></span>
                </div>
                <div class="fs-4 fw-bold text-dark">{{ number_format($totalCount) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Deposit entries found') }}</div>
            </div>
        </div>
    </div>
</div>

{{-- SEARCH & FILTER FORM --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px;">
    <div class="card-body p-3 p-md-4">
        <form method="GET" action="{{ route('collection.savings.list') }}">
            <input type="hidden" name="frequency" value="{{ $frequency }}">
            <div class="row g-2 align-items-end">
                <div class="col-12 col-sm-6 col-md-3">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Member Search') }}</label>
                    <div class="input-group input-group-sm">
                        <span class="input-group-text bg-light border-end-0"><i class="bi bi-person"></i></span>
                        <input type="text" name="member" class="form-control border-start-0" placeholder="{{ __('Name, Phone, Member No...') }}" value="{{ request('member') }}">
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Account No') }}</label>
                    <div class="input-group input-group-sm">
                        <span class="input-group-text bg-light border-end-0"><i class="bi bi-hash"></i></span>
                        <input type="text" name="account_no" class="form-control border-start-0" placeholder="{{ __('e.g. MS-000001') }}" value="{{ request('account_no') }}">
                    </div>
                </div>
                <div class="col-12 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Field Officer') }}</label>
                    <select name="field_officer_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Officers') }}</option>
                        @foreach ($officers as $off)
                            <option value="{{ $off->id }}" @selected(request('field_officer_id') == $off->id)>{{ $off->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-12 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Area') }}</label>
                    <select name="area_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Areas') }}</option>
                        @foreach ($areas as $area)
                            <option value="{{ $area->id }}" @selected(request('area_id') == $area->id)>{{ $area->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-12 col-sm-6 col-md-3">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Date Range') }}</label>
                    <div class="input-group input-group-sm">
                        <input type="date" name="date_from" class="form-control" value="{{ request('date_from') }}" title="{{ __('From Date') }}">
                        <span class="input-group-text bg-light text-muted">to</span>
                        <input type="date" name="date_to" class="form-control" value="{{ request('date_to') }}" title="{{ __('To Date') }}">
                    </div>
                </div>
                <div class="col-12 d-flex justify-content-end gap-2 mt-3 pt-2 border-top">
                    <a href="{{ route('collection.savings.list', ['frequency' => $frequency]) }}" class="btn btn-outline-secondary btn-sm px-3 rounded-pill">
                        <i class="bi bi-arrow-counterclockwise me-1"></i>{{ __('Reset') }}
                    </a>
                    <button type="submit" class="btn btn-primary btn-sm px-4 rounded-pill fw-semibold shadow-sm">
                        <i class="bi bi-search me-1"></i>{{ __('Apply Filters') }}
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>

@if (session('success'))
    <div class="alert alert-success alert-dismissible fade show rounded-3 shadow-sm border-0 mb-3">
        <i class="bi bi-check-circle-fill me-2"></i>{{ session('success') }}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
@endif
@if (session('error'))
    <div class="alert alert-danger alert-dismissible fade show rounded-3 shadow-sm border-0 mb-3">
        <i class="bi bi-exclamation-triangle-fill me-2"></i>{{ session('error') }}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
@endif

{{-- DATA TABLE --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; overflow: hidden;">
    <div class="card-header bg-white py-3 px-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
        <span class="fw-bold text-dark d-flex align-items-center gap-2">
            <i class="bi bi-table text-primary"></i>
            <span>{{ __('Deposit Collections') }}</span>
            <span class="badge bg-light text-secondary border fw-medium rounded-pill px-2.5">{{ $transactions->total() }} {{ __('records') }}</span>
        </span>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive" style="min-height: 250px;">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                    <tr>
                        <th class="ps-3" style="width: 45px;">#</th>
                        <th>{{ __('Txn No') }}</th>
                        <th>{{ __('Date') }}</th>
                        <th>{{ __('Member') }}</th>
                        <th>{{ __('Account & Program') }}</th>
                        <th>{{ __('Area') }}</th>
                        <th>{{ __('Officer') }}</th>
                        <th class="text-end">{{ __('Amount Collected') }}</th>
                        <th>{{ __('Method') }}</th>
                        <th>{{ __('Notes') }}</th>
                        <th class="text-end pe-3">{{ __('Actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($transactions as $index => $txn)
                        @php
                            $acc = $txn->account;
                            $mem = $txn->member;
                            $grossAmt = (float) ($txn->gross_amount ?? (($txn->amount ?? 0) + ($txn->fund_amount ?? 0)));
                            $fundAmt = (float) ($txn->fund_amount ?? 0);
                            $netAmt = (float) $txn->amount;
                        @endphp
                        <tr>
                            <td class="ps-3 text-muted small">{{ $transactions->firstItem() + $index }}</td>
                            <td>
                                <a href="{{ route('savings.receipts.show', ['type' => 'savings', 'id' => $txn->id]) }}" 
                                   class="badge bg-light text-primary border font-monospace text-decoration-none fw-semibold">
                                    {{ $txn->txn_no }}
                                </a>
                            </td>
                            <td>
                                <div class="fw-semibold text-dark">{{ $txn->txn_date->format('d-m-Y') }}</div>
                                <div class="text-muted small" style="font-size: 0.75rem;">{{ $txn->created_at->format('h:i A') }}</div>
                            </td>
                            <td>
                                @if ($mem)
                                    <a href="{{ route('members.show', $mem) }}" class="fw-bold text-dark text-decoration-none d-block">{{ $mem->name }}</a>
                                    <div class="text-muted small" style="font-size: 0.75rem;">
                                        <span><i class="bi bi-person-vcard me-1"></i>{{ $mem->member_no }}</span>
                                        @if ($mem->mobile)
                                            <span class="ms-1.5">• <i class="bi bi-telephone me-1"></i>{{ $mem->mobile }}</span>
                                        @endif
                                    </div>
                                @else
                                    <span class="text-muted">—</span>
                                @endif
                            </td>
                            <td>
                                @if ($acc)
                                    <div class="fw-semibold text-primary font-monospace">{{ $acc->account_no }}</div>
                                    <div class="text-muted small d-flex align-items-center gap-1" style="font-size: 0.75rem;">
                                        <span>{{ $acc->program?->name }}</span>
                                        <span class="badge bg-light text-secondary border px-1.5 py-0.5" style="font-size: 0.68rem;">{{ __(ucfirst($acc->program?->frequency ?? '')) }}</span>
                                    </div>
                                @else
                                    <span class="text-muted">—</span>
                                @endif
                            </td>
                            <td>
                                @php $areaName = $txn->area?->name ?? $acc?->area?->name; @endphp
                                @if ($areaName)
                                    <span class="badge bg-light text-secondary border">{{ $areaName }}</span>
                                @else
                                    <span class="text-muted">—</span>
                                @endif
                            </td>
                            <td>
                                <div class="small fw-medium text-dark">{{ $txn->fieldOfficer?->name ?? $txn->receiver?->name ?? '—' }}</div>
                            </td>
                            <td class="text-end">
                                <span class="fw-bold text-success fs-6">৳{{ number_format($grossAmt, 2) }}</span>
                                @if ($fundAmt > 0)
                                    <small class="text-muted d-block" style="font-size: 0.72rem;">
                                        (৳{{ number_format($netAmt, 2) }} + ৳{{ number_format($fundAmt, 2) }} {{ __('Fund') }})
                                    </small>
                                @endif
                            </td>
                            <td>
                                <span class="badge bg-success-subtle text-success text-capitalize">
                                    {{ $txn->payment_method ?? 'cash' }}
                                </span>
                            </td>
                            <td>
                                <span class="text-muted small text-truncate d-inline-block" style="max-width: 140px;" title="{{ $txn->notes }}">
                                    {{ $txn->notes ?? '—' }}
                                </span>
                            </td>
                            <td class="text-end pe-3">
                                <div class="d-flex justify-content-end align-items-center gap-1">
                                    {{-- Receipt link (all users) --}}
                                    <a href="{{ route('savings.receipts.show', ['type' => 'savings', 'id' => $txn->id]) }}" 
                                       class="btn btn-sm btn-outline-secondary rounded-circle px-2 py-1" title="{{ __('View Receipt') }}">
                                        <i class="bi bi-receipt"></i>
                                    </a>

                                    {{-- Admin Only: Edit & Delete --}}
                                    @if(auth()->user()->hasAnyRole(['admin', 'super_admin']))
                                        <button type="button" class="btn btn-sm btn-outline-primary rounded-circle px-2 py-1 edit-savings-btn"
                                            data-bs-toggle="modal" data-bs-target="#editSavingsModal"
                                            data-action="{{ route('collection.savings.transactions.update', $txn) }}"
                                            data-txn-no="{{ $txn->txn_no }}"
                                            data-amount="{{ $txn->amount }}"
                                            data-fund="{{ $txn->fund_amount ?? 0 }}"
                                            data-officer="{{ $txn->field_officer_id ?? ($txn->received_by ?? '') }}"
                                            data-date="{{ $txn->txn_date->toDateString() }}"
                                            data-notes="{{ $txn->notes }}" title="{{ __('Edit (Admin)') }}">
                                            <i class="bi bi-pencil"></i>
                                        </button>
                                        <form method="POST" action="{{ route('collection.savings.transactions.destroy', $txn) }}" class="d-inline delete-savings-form">
                                            @csrf
                                            @method('DELETE')
                                            <button type="button" class="btn btn-sm btn-outline-danger rounded-circle px-2 py-1 delete-savings-btn"
                                                data-txn-no="{{ $txn->txn_no }}"
                                                data-member="{{ $txn->member->name ?? '' }}"
                                                data-amount="৳{{ number_format($grossAmt, 2) }}"
                                                title="{{ __('Delete (Admin)') }}">
                                                <i class="bi bi-trash"></i>
                                            </button>
                                        </form>
                                    @endif
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="11" class="text-center py-5 text-muted">
                                <div class="py-4">
                                    <i class="bi bi-inbox fs-1 text-muted d-block mb-2"></i>
                                    <h6 class="fw-bold text-dark mb-1">{{ __('No savings deposits found') }}</h6>
                                    <p class="small text-muted mb-0">{{ __('Try adjusting your filter criteria or frequency tab.') }}</p>
                                </div>
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if ($transactions->hasPages())
        <div class="card-footer bg-white border-top py-3 px-4 d-flex justify-content-between align-items-center">
            <div class="small text-muted">
                {{ __('Showing') }} {{ $transactions->firstItem() }} {{ __('to') }} {{ $transactions->lastItem() }} {{ __('of') }} {{ $transactions->total() }} {{ __('entries') }}
            </div>
            <div>
                {{ $transactions->links() }}
            </div>
        </div>
    @endif
</div>

{{-- EDIT SAVINGS COLLECTION MODAL (ADMIN ONLY) --}}
@if(auth()->user()->hasAnyRole(['admin', 'super_admin']))
<div class="modal fade" id="editSavingsModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <form method="POST" id="editSavingsForm">
            @csrf
            <div class="modal-content border-0 shadow-lg" style="border-radius: 16px;">
                <div class="modal-header bg-primary text-white">
                    <h5 class="modal-title fw-bold">
                        <i class="bi bi-pencil-square me-2"></i>{{ __('Edit Savings Deposit') }}
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label text-muted small fw-semibold">{{ __('Transaction No') }}</label>
                        <input type="text" class="form-control bg-light font-monospace fw-bold" id="editSavingsTxnNo" disabled>
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Net Deposit Amount') }} (৳) <span class="text-danger">*</span></label>
                            <input type="number" name="amount" step="0.01" min="0.01" class="form-control fw-bold text-success fs-5" id="editSavingsAmount" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Welfare Fund') }} (৳)</label>
                            <input type="number" name="fund_amount" step="0.01" min="0" class="form-control text-primary" id="editSavingsFund">
                        </div>
                    </div>
                    <div class="row g-3 mt-1">
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Transaction Date') }} <span class="text-danger">*</span></label>
                            <input type="date" name="txn_date" class="form-control" id="editSavingsDate" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Field Officer / Collector') }}</label>
                            <select name="field_officer_id" id="editSavingsOfficer" class="form-select">
                                <option value="">{{ __('-- Select Officer --') }}</option>
                                @foreach ($officers as $off)
                                    <option value="{{ $off->id }}">{{ $off->name }}</option>
                                @endforeach
                            </select>
                        </div>
                    </div>
                    <div class="mt-3">
                        <label class="form-label text-muted small fw-semibold">{{ __('Notes / Voucher') }}</label>
                        <textarea name="notes" class="form-control" id="editSavingsNotes" rows="2" placeholder="{{ __('Optional note or voucher reference') }}"></textarea>
                    </div>
                </div>
                <div class="modal-footer bg-light px-4 py-2.5">
                    <button type="button" class="btn btn-secondary btn-sm rounded-pill px-3" data-bs-dismiss="modal">{{ __('Cancel') }}</button>
                    <button type="submit" class="btn btn-primary btn-sm rounded-pill px-4 fw-semibold shadow-sm">
                        <i class="bi bi-check-lg me-1"></i>{{ __('Save Changes') }}
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>
@endif

{{-- RECORD DEPOSIT MODAL --}}
<div class="modal fade" id="newDepositModal" tabindex="-1" aria-labelledby="newDepositModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <form method="POST" action="{{ route('collection.savings.store', in_array($frequency, ['daily', 'weekly', 'monthly', 'all']) ? $frequency : 'daily') }}" id="newDepositForm" class="modal-content border-0 shadow-lg" style="border-radius: 18px; overflow: hidden;">
            @csrf @idempotencyKey
            <input type="hidden" name="redirect_to" value="{{ url()->full() }}">
            <div class="modal-header bg-success text-white py-3 px-4">
                <div class="d-flex align-items-center gap-2.5">
                    <span class="p-2 rounded-circle bg-white text-success d-inline-flex align-items-center justify-content-center shadow-sm" style="width: 38px; height: 38px;">
                        <i class="bi bi-wallet2 fs-5"></i>
                    </span>
                    <div>
                        <h5 class="modal-title fw-bold text-white mb-0" id="newDepositModalLabel">{{ __('Record Savings Deposit') }}</h5>
                        <div class="text-white-50 small" style="font-size: 0.78rem;">{{ __('Post a new savings deposit collection immediately') }}</div>
                    </div>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4">
                <div class="row g-3">
                    <div class="col-12">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Savings Account') }} <span class="text-danger">*</span></label>
                        <select name="account_id" id="modalDepositAccountId" class="form-select" required data-placeholder="{{ $frequency === 'all' ? __('-- Search & Select Savings Account --') : __('-- Search & Select :freq Account --', ['freq' => __(ucfirst($frequency))]) }}">
                            <option value=""></option>
                            @if ($frequency === 'all')
                                @php
                                    $groupedAccounts = $accountOptions->groupBy(fn ($acc) => $acc->program?->frequency ?? 'other');
                                @endphp
                                @foreach (['daily' => __('Daily Savings Accounts'), 'weekly' => __('Weekly Savings Accounts'), 'monthly' => __('Monthly Savings Accounts')] as $gKey => $gLabel)
                                    @if (isset($groupedAccounts[$gKey]) && $groupedAccounts[$gKey]->isNotEmpty())
                                        <optgroup label="{{ $gLabel }}">
                                            @foreach ($groupedAccounts[$gKey] as $acc)
                                                <option value="{{ $acc->id }}"
                                                        data-member="{{ $acc->member?->name }} ({{ $acc->member?->member_no }})"
                                                        data-mobile="{{ $acc->member?->mobile ?? '' }}"
                                                        data-balance="{{ number_format($acc->current_balance, 2) }}"
                                                        data-expected="{{ (float) ($acc->expected_deposit ?? 0) }}"
                                                        data-frequency="{{ $acc->program?->frequency }}"
                                                        data-area="{{ $acc->area?->name ?? '' }}"
                                                        data-officer="{{ $acc->field_officer_id }}">
                                                    {{ $acc->account_no }} — {{ $acc->member?->name }} ({{ $acc->member?->member_no }}) — ৳{{ number_format($acc->expected_deposit ?? 0, 0) }}
                                                </option>
                                            @endforeach
                                        </optgroup>
                                    @endif
                                @endforeach
                            @else
                                @foreach ($accountOptions as $acc)
                                    <option value="{{ $acc->id }}"
                                            data-member="{{ $acc->member?->name }} ({{ $acc->member?->member_no }})"
                                            data-mobile="{{ $acc->member?->mobile ?? '' }}"
                                            data-balance="{{ number_format($acc->current_balance, 2) }}"
                                            data-expected="{{ (float) ($acc->expected_deposit ?? 0) }}"
                                            data-frequency="{{ $acc->program?->frequency }}"
                                            data-area="{{ $acc->area?->name ?? '' }}"
                                            data-officer="{{ $acc->field_officer_id }}">
                                        {{ $acc->account_no }} — {{ $acc->member?->name }} ({{ $acc->member?->member_no }}) — ৳{{ number_format($acc->expected_deposit ?? 0, 0) }}
                                    </option>
                                @endforeach
                            @endif
                        </select>
                    </div>

                    {{-- Dynamic Account Info Banner --}}
                    <div class="col-12" id="modalAccountInfoBox" style="display: none;">
                        <div class="p-3 rounded-3 border bg-light-subtle d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <div>
                                <div class="fw-bold text-dark fs-6" id="modalInfoMemberName"></div>
                                <div class="text-muted small mt-0.5">
                                    <span class="me-3"><i class="bi bi-geo-alt me-1 text-secondary"></i><span id="modalInfoArea"></span></span>
                                    <span><i class="bi bi-telephone me-1 text-secondary"></i><span id="modalInfoMobile"></span></span>
                                </div>
                            </div>
                            <div class="text-end">
                                <span class="badge bg-primary-subtle text-primary rounded-pill me-1 text-uppercase fw-semibold" id="modalInfoFreq"></span>
                                <span class="text-muted small d-block mt-1">{{ __('Current Balance') }}: <strong class="text-success fs-6">৳<span id="modalInfoBalance">0.00</span></strong></span>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-7">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Deposit Amount') }} <span class="text-danger">*</span></label>
                        <div class="input-group">
                            <span class="input-group-text bg-success-subtle text-success fw-bold border-end-0 px-3 fs-5">৳</span>
                            <input type="number" step="0.01" min="0.01" name="amount" id="modalDepositAmount" 
                                   class="form-control form-control-lg fw-bold text-dark border-start-0 ps-1" 
                                   placeholder="0.00" required style="font-size: 1.35rem;">
                        </div>
                        {{-- Quick amount chips --}}
                        <div class="d-flex gap-1.5 flex-wrap mt-2">
                            <span class="text-muted small align-self-center me-1" style="font-size: 0.75rem;">{{ __('Quick') }}:</span>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 rounded-pill quick-amount-btn" data-amount="expected" id="quickExpectedBtn" style="display: none; font-size: 0.78rem;">
                                {{ __('Expected') }} (<span id="quickExpectedVal">0</span>)
                            </button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-amount-btn" data-amount="50" style="font-size: 0.78rem;">+50</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-amount-btn" data-amount="100" style="font-size: 0.78rem;">+100</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-amount-btn" data-amount="200" style="font-size: 0.78rem;">+200</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-amount-btn" data-amount="500" style="font-size: 0.78rem;">+500</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-amount-btn" data-amount="1000" style="font-size: 0.78rem;">+1,000</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-amount-btn" data-amount="3000" style="font-size: 0.78rem;">+3,000</button>
                        </div>
                        <div id="modalMonthlyWelfareNotice" class="alert alert-warning py-1.5 px-2.5 mt-2 mb-0 small rounded-2" style="display: none; font-size: 0.76rem;">
                            <i class="bi bi-info-circle-fill me-1"></i>
                            {{ __('Note: For monthly savings, ৳50 per ৳3,000 deposit is deposited into the welfare fund and the rest into member savings.') }}
                        </div>
                    </div>

                    <div class="col-md-5">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Collection Date') }} <span class="text-danger">*</span></label>
                        <input type="date" name="txn_date" class="form-control form-control-lg text-dark" value="{{ date('Y-m-d') }}" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Payment Method') }}</label>
                        <select name="payment_method" class="form-select">
                            <option value="cash" selected>{{ __('Cash') }}</option>
                            <option value="bank">{{ __('Bank') }}</option>
                            <option value="bkash">bKash</option>
                            <option value="nagad">Nagad</option>
                            <option value="other">{{ __('Other') }}</option>
                        </select>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Field Officer') }}</label>
                        @if (auth()->user()->hasAnyRole(['admin', 'super_admin', 'manager']))
                            <select name="field_officer_id" id="modalDepositOfficer" class="form-select">
                                <option value="">{{ __('-- Select Officer --') }}</option>
                                @foreach ($officers as $officer)
                                    <option value="{{ $officer->id }}" @selected(auth()->id() === $officer->id)>{{ $officer->name }}</option>
                                @endforeach
                            </select>
                        @else
                            <input type="text" class="form-control bg-light" value="{{ auth()->user()->name }}" readonly>
                        @endif
                    </div>

                    <div class="col-12">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Notes / Remarks') }}</label>
                        <input type="text" name="notes" class="form-control" placeholder="{{ __('Optional remarks or voucher reference') }}">
                    </div>
                </div>
            </div>
            <div class="modal-footer bg-light px-4 py-3">
                <button type="button" class="btn btn-secondary rounded-pill px-3" data-bs-dismiss="modal">{{ __('Cancel') }}</button>
                <button type="submit" class="btn btn-success fw-bold rounded-pill px-4 shadow-sm" id="btnSubmitDeposit">
                    <i class="bi bi-check-circle-fill me-1"></i> {{ __('Save Deposit') }}
                </button>
            </div>
        </form>
    </div>
</div>

@push('scripts')
<script>
    (function () {
        // Select2 & Modal Handler for New Deposit
        const $depositModal = $('#newDepositModal');
        const $accountSelect = $('#modalDepositAccountId');
        let currentExpected = 0;

        $depositModal.on('shown.bs.modal', function () {
            if (!$accountSelect.hasClass('select2-hidden-accessible')) {
                $accountSelect.select2({
                    theme: 'bootstrap-5',
                    dropdownParent: $depositModal,
                    width: '100%',
                    placeholder: $accountSelect.data('placeholder') || '{{ __('-- Select Savings Account --') }}',
                    allowClear: true
                });
            }
            $accountSelect.select2('open');
        });

        $depositModal.on('hidden.bs.modal', function () {
            if ($accountSelect.hasClass('select2-hidden-accessible')) {
                $accountSelect.val('').trigger('change');
            }
            $('#modalAccountInfoBox').hide();
            $('#modalDepositAmount').val('');
            $('#quickExpectedBtn').hide();
            $('#modalMonthlyWelfareNotice').hide();
            currentExpected = 0;
        });

        function handleAccountChange() {
            const opt = $accountSelect.find(':selected')[0];
            if (!opt || !opt.value) {
                $('#modalAccountInfoBox').hide();
                $('#quickExpectedBtn').hide();
                $('#modalMonthlyWelfareNotice').hide();
                currentExpected = 0;
                return;
            }

            const member = opt.dataset.member || '';
            const mobile = opt.dataset.mobile || '—';
            const balance = opt.dataset.balance || '0.00';
            const expected = parseFloat(opt.dataset.expected) || 0;
            const freq = opt.dataset.frequency || '';
            const area = opt.dataset.area || '—';
            const officer = opt.dataset.officer || '';

            currentExpected = expected;

            $('#modalInfoMemberName').text(member);
            $('#modalInfoArea').text(area);
            $('#modalInfoMobile').text(mobile);
            $('#modalInfoBalance').text(balance);
            $('#modalInfoFreq').text(freq);
            $('#modalAccountInfoBox').slideDown(150);

            if (expected > 0) {
                $('#quickExpectedVal').text('৳' + Math.round(expected));
                $('#quickExpectedBtn').show();
                if (!$('#modalDepositAmount').val() || parseFloat($('#modalDepositAmount').val()) === 0) {
                    $('#modalDepositAmount').val(expected);
                }
            } else {
                $('#quickExpectedBtn').hide();
            }

            if (freq === 'monthly') {
                $('#modalMonthlyWelfareNotice').slideDown(150);
            } else {
                $('#modalMonthlyWelfareNotice').slideUp(150);
            }

            if (officer && $('#modalDepositOfficer').length) {
                $('#modalDepositOfficer').val(officer);
            }
        }

        $accountSelect.on('select2:select change', handleAccountChange);

        // Quick amount buttons
        document.querySelectorAll('.quick-amount-btn').forEach(btn => {
            btn.addEventListener('click', function () {
                const add = this.dataset.amount;
                if (add === 'expected') {
                    if (currentExpected > 0) {
                        amountInput.value = currentExpected;
                    }
                } else {
                    const addNum = parseFloat(add) || 0;
                    const curNum = parseFloat(amountInput.value) || 0;
                    amountInput.value = (curNum === 0) ? addNum : (curNum + addNum);
                }
            });
        });

        // Edit Modal Handler
        const form = document.getElementById('editSavingsForm');
        if (form) {
            document.querySelectorAll('.edit-savings-btn').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    form.action = btn.dataset.action;
                    document.getElementById('editSavingsTxnNo').value = btn.dataset.txnNo;
                    document.getElementById('editSavingsAmount').value = btn.dataset.amount;
                    document.getElementById('editSavingsFund').value = btn.dataset.fund || 0;
                    document.getElementById('editSavingsDate').value = btn.dataset.date;
                    document.getElementById('editSavingsOfficer').value = btn.dataset.officer || '';
                    document.getElementById('editSavingsNotes').value = btn.dataset.notes || '';
                });
            });
        }

        // SweetAlert Delete Confirmation
        document.querySelectorAll('.delete-savings-btn').forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                e.preventDefault();
                const form = this.closest('form');
                const txnNo = this.dataset.txnNo;
                const member = this.dataset.member ? `for <strong>${this.dataset.member}</strong>` : '';
                const amount = this.dataset.amount;

                Swal.fire({
                    title: '{{ __('Delete Savings Collection?') }}',
                    html: `Are you sure you want to delete collection <strong>${txnNo}</strong> ${member} of <strong>${amount}</strong>?<br><br><span class="text-danger small"><i class="bi bi-exclamation-triangle-fill me-1"></i>{{ __('The deposit will be permanently deleted, account balance restored, and linked cash register updated.') }}</span>`,
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#dc3545',
                    cancelButtonColor: '#6c757d',
                    confirmButtonText: '<i class="bi bi-trash me-1"></i> {{ __('Yes, Delete') }}',
                    cancelButtonText: '{{ __('Cancel') }}',
                    focusCancel: true
                }).then((result) => {
                    if (result.isConfirmed) {
                        form.submit();
                    }
                });
            });
        });
    })();
</script>
@endpush
@endsection
