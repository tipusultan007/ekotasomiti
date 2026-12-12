@extends('layouts.app')

@section('title', __('Loan Collection List'))

@section('content')
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
    <div>
        <h4 class="mb-1 fw-bold text-dark d-flex align-items-center gap-2">
            <span class="p-2 rounded-3 bg-success-subtle text-success d-inline-flex align-items-center justify-content-center" style="width: 36px; height: 36px;">
                <i class="bi bi-journal-arrow-down fs-5"></i>
            </span>
            <span>{{ __('Loan Collection List') }}</span>
        </h4>
        <div class="text-muted small">{{ __('All loan installment repayments with frequency tabs, search filters, and receipt management') }}</div>
    </div>
    <div class="d-flex align-items-center gap-2 flex-wrap">
        <a href="{{ route('collection.loans.sheet', in_array($frequency, ['daily', 'weekly', 'monthly']) ? $frequency : 'daily') }}" class="btn btn-outline-success btn-sm rounded-pill px-3 fw-semibold">
            <i class="bi bi-calendar3 me-1"></i>{{ __('Collection Sheet') }}
        </a>
        <button type="button" class="btn btn-success btn-sm rounded-pill px-3 fw-semibold shadow-sm" data-bs-toggle="modal" data-bs-target="#newRepaymentModal">
            <i class="bi bi-plus-circle me-1"></i>{{ __('Record Repayment') }}
        </button>
    </div>
</div>

{{-- FREQUENCY TABS --}}
@php
    $freqTabs = [
        'daily' => ['label' => __('Daily Loans'), 'icon' => 'bi-calendar-day', 'color' => 'success'],
        'weekly' => ['label' => __('Weekly Loans'), 'icon' => 'bi-calendar-week', 'color' => 'primary'],
        'monthly' => ['label' => __('Monthly Loans'), 'icon' => 'bi-calendar-month', 'color' => 'info'],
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
            <a class="nav-link rounded-pill px-3 py-1.5 fw-semibold {{ $frequency === $fKey ? 'active bg-success text-white' : 'text-secondary' }}" 
               href="{{ route('collection.loans.list', $queryPreserved) }}">
                <i class="bi {{ $fData['icon'] }} me-1"></i>{{ $fData['label'] }}
            </a>
        </li>
    @endforeach
</ul>

{{-- SUMMARY KPI CARDS --}}
<div class="row g-3 mb-4">
    <div class="col-6 col-lg">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #059669 !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Total Collected') }}</span>
                    <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1"><i class="bi bi-cash-stack"></i></span>
                </div>
                <div class="fs-4 fw-bold text-success">৳{{ number_format($totalCollected, 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Gross repayments received') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #2563eb !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Principal Paid') }}</span>
                    <span class="badge bg-primary-subtle text-primary rounded-pill px-2 py-1"><i class="bi bi-bank"></i></span>
                </div>
                <div class="fs-4 fw-bold text-primary">৳{{ number_format($totalPrincipal, 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Principal recovered') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #7c3aed !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Interest Paid') }}</span>
                    <span class="badge bg-purple-subtle text-purple rounded-pill px-2 py-1" style="background:#ede9fe; color:#6d28d9;"><i class="bi bi-percent"></i></span>
                </div>
                <div class="fs-4 fw-bold" style="color: #6d28d9;">৳{{ number_format($totalInterest, 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Income interest earnings') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #f59e0b !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Welfare Fund') }}</span>
                    <span class="badge bg-warning-subtle text-warning rounded-pill px-2 py-1"><i class="bi bi-heart-fill"></i></span>
                </div>
                <div class="fs-4 fw-bold text-warning">৳{{ number_format($totalFund, 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Fund contributions') }}</div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #64748b !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Repayments') }}</span>
                    <span class="badge bg-secondary-subtle text-secondary rounded-pill px-2 py-1"><i class="bi bi-receipt"></i></span>
                </div>
                <div class="fs-4 fw-bold text-dark">{{ number_format($totalCount) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Total collected entries') }}</div>
            </div>
        </div>
    </div>
</div>

{{-- SEARCH & FILTER FORM --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px;">
    <div class="card-body p-3 p-md-4">
        <form method="GET" action="{{ route('collection.loans.list') }}">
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
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Loan No') }}</label>
                    <div class="input-group input-group-sm">
                        <span class="input-group-text bg-light border-end-0"><i class="bi bi-hash"></i></span>
                        <input type="text" name="loan_no" class="form-control border-start-0" placeholder="{{ __('e.g. DL-000001') }}" value="{{ request('loan_no') }}">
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
                    <a href="{{ route('collection.loans.list', ['frequency' => $frequency]) }}" class="btn btn-outline-secondary btn-sm px-3 rounded-pill">
                        <i class="bi bi-arrow-counterclockwise me-1"></i>{{ __('Reset') }}
                    </a>
                    <button type="submit" class="btn btn-success btn-sm px-4 rounded-pill fw-semibold shadow-sm">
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
            <i class="bi bi-table text-success"></i>
            <span>{{ __('Loan Repayment Collections') }}</span>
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
                        <th>{{ __('Loan & Product') }}</th>
                        <th>{{ __('Area') }}</th>
                        <th>{{ __('Officer') }}</th>
                        <th class="text-end">{{ __('Principal') }}</th>
                        <th class="text-end">{{ __('Interest') }}</th>
                        <th class="text-end">{{ __('Total Paid') }}</th>
                        <th>{{ __('Method') }}</th>
                        <th>{{ __('Status') }}</th>
                        <th>{{ __('Notes') }}</th>
                        <th class="text-end pe-3">{{ __('Actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($transactions as $index => $txn)
                        @php
                            $loan = $txn->loan;
                            $mem = $txn->member;
                            $grossAmt = (float) ($txn->gross_amount ?? (($txn->amount ?? 0) + ($txn->fund_amount ?? 0)));
                            $fundAmt = (float) ($txn->fund_amount ?? 0);
                        @endphp
                        <tr>
                            <td class="ps-3 text-muted small">{{ $transactions->firstItem() + $index }}</td>
                            <td>
                                <a href="{{ route('savings.receipts.show', ['type' => 'loan', 'id' => $txn->id]) }}" 
                                   class="badge bg-light text-success border font-monospace text-decoration-none fw-semibold">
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
                                @if ($loan)
                                    <a href="{{ route('loans.show', $loan) }}" class="fw-semibold text-success font-monospace text-decoration-none d-block">
                                        {{ $loan->loan_no }}
                                    </a>
                                    <div class="text-muted small d-flex align-items-center gap-1" style="font-size: 0.75rem;">
                                        <span>{{ $loan->product?->name }}</span>
                                        <span class="badge bg-light text-secondary border px-1.5 py-0.5" style="font-size: 0.68rem;">{{ __(ucfirst($loan->frequency ?? '')) }}</span>
                                    </div>
                                @else
                                    <span class="text-muted">—</span>
                                @endif
                            </td>
                            <td>
                                @php $areaName = $txn->area?->name ?? $loan?->area?->name; @endphp
                                @if ($areaName)
                                    <span class="badge bg-light text-secondary border">{{ $areaName }}</span>
                                @else
                                    <span class="text-muted">—</span>
                                @endif
                            </td>
                            <td>
                                <div class="small fw-medium text-dark">{{ $txn->fieldOfficer?->name ?? $txn->receiver?->name ?? '—' }}</div>
                            </td>
                            <td class="text-end fw-semibold text-primary">৳{{ number_format($txn->principal_paid, 2) }}</td>
                            <td class="text-end fw-semibold" style="color: #6d28d9;">৳{{ number_format($txn->interest_paid, 2) }}</td>
                            <td class="text-end">
                                <span class="fw-bold text-success fs-6">৳{{ number_format($grossAmt, 2) }}</span>
                                @if ($fundAmt > 0)
                                    <small class="text-muted d-block" style="font-size: 0.72rem;">
                                        (৳{{ number_format($txn->amount, 2) }} + ৳{{ number_format($fundAmt, 2) }} {{ __('Fund') }})
                                    </small>
                                @endif
                            </td>
                            <td>
                                <span class="badge bg-success-subtle text-success text-capitalize">
                                    {{ $txn->payment_method ?? 'cash' }}
                                </span>
                            </td>
                            <td>
                                <span class="badge {{ $txn->status === 'posted' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger' }} rounded-pill px-2">
                                    {{ __(ucfirst($txn->status)) }}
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
                                    <a href="{{ route('savings.receipts.show', ['type' => 'loan', 'id' => $txn->id]) }}" 
                                       class="btn btn-sm btn-outline-secondary rounded-circle px-2 py-1" title="{{ __('View Receipt') }}">
                                        <i class="bi bi-receipt"></i>
                                    </a>

                                    {{-- Admin Only: Edit & Delete --}}
                                    @if(auth()->user()->hasAnyRole(['admin', 'super_admin']))
                                        @if ($txn->status === 'posted')
                                            <button type="button" class="btn btn-sm btn-outline-primary rounded-circle px-2 py-1 edit-loan-btn"
                                                data-bs-toggle="modal" data-bs-target="#editLoanModal"
                                                data-action="{{ route('collection.loans.transactions.update', $txn) }}"
                                                data-txn-no="{{ $txn->txn_no }}"
                                                data-amount="{{ $txn->amount }}"
                                                data-fund="{{ $txn->fund_amount ?? 0 }}"
                                                data-officer="{{ $txn->field_officer_id ?? ($txn->received_by ?? '') }}"
                                                data-date="{{ $txn->txn_date->toDateString() }}"
                                                data-notes="{{ $txn->notes }}" title="{{ __('Edit (Admin)') }}">
                                                <i class="bi bi-pencil"></i>
                                            </button>
                                            <form method="POST" action="{{ route('collection.loans.transactions.destroy', $txn) }}" class="d-inline delete-loan-form">
                                                @csrf
                                                @method('DELETE')
                                                <button type="button" class="btn btn-sm btn-outline-danger rounded-circle px-2 py-1 delete-loan-btn"
                                                    data-txn-no="{{ $txn->txn_no }}"
                                                    data-member="{{ $txn->member->name ?? '' }}"
                                                    data-amount="৳{{ number_format($grossAmt, 2) }}"
                                                    title="{{ __('Delete (Admin)') }}">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </form>
                                        @endif
                                    @endif
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="14" class="text-center py-5 text-muted">
                                <div class="py-4">
                                    <i class="bi bi-inbox fs-1 text-muted d-block mb-2"></i>
                                    <h6 class="fw-bold text-dark mb-1">{{ __('No loan repayments found') }}</h6>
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

{{-- EDIT LOAN REPAYMENT MODAL (ADMIN ONLY) --}}
@if(auth()->user()->hasAnyRole(['admin', 'super_admin']))
<div class="modal fade" id="editLoanModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <form method="POST" id="editLoanForm">
            @csrf
            <div class="modal-content border-0 shadow-lg" style="border-radius: 16px;">
                <div class="modal-header bg-success text-white">
                    <h5 class="modal-title fw-bold">
                        <i class="bi bi-pencil-square me-2"></i>{{ __('Edit Loan Repayment') }}
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label text-muted small fw-semibold">{{ __('Transaction No') }}</label>
                        <input type="text" class="form-control bg-light font-monospace fw-bold" id="editLoanTxnNo" disabled>
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Repayment Amount') }} (৳) <span class="text-danger">*</span></label>
                            <input type="number" name="amount" step="0.01" min="0.01" class="form-control fw-bold text-success fs-5" id="editLoanAmount" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Welfare Fund') }} (৳)</label>
                            <input type="number" name="fund_amount" step="0.01" min="0" class="form-control text-primary" id="editLoanFund">
                        </div>
                    </div>
                    <div class="row g-3 mt-1">
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Collection Date') }} <span class="text-danger">*</span></label>
                            <input type="date" name="collection_date" class="form-control" id="editLoanDate" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label text-muted small fw-semibold">{{ __('Field Officer / Collector') }}</label>
                            <select name="field_officer_id" id="editLoanOfficer" class="form-select">
                                <option value="">{{ __('-- Select Officer --') }}</option>
                                @foreach ($officers as $off)
                                    <option value="{{ $off->id }}">{{ $off->name }}</option>
                                @endforeach
                            </select>
                        </div>
                    </div>
                    <div class="mt-3">
                        <label class="form-label text-muted small fw-semibold">{{ __('Notes / Voucher') }}</label>
                        <textarea name="notes" class="form-control" id="editLoanNotes" rows="2" placeholder="{{ __('Optional note or voucher reference') }}"></textarea>
                    </div>
                </div>
                <div class="modal-footer bg-light px-4 py-2.5">
                    <button type="button" class="btn btn-secondary btn-sm rounded-pill px-3" data-bs-dismiss="modal">{{ __('Cancel') }}</button>
                    <button type="submit" class="btn btn-success btn-sm rounded-pill px-4 fw-semibold shadow-sm">
                        <i class="bi bi-check-lg me-1"></i>{{ __('Save Changes') }}
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>
@endif

{{-- RECORD REPAYMENT MODAL --}}
<div class="modal fade" id="newRepaymentModal" tabindex="-1" aria-labelledby="newRepaymentModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <form method="POST" action="{{ route('collection.loans.store', in_array($frequency, ['daily', 'weekly', 'monthly', 'all']) ? $frequency : 'daily') }}" id="newRepaymentForm" class="modal-content border-0 shadow-lg" style="border-radius: 18px; overflow: hidden;">
            @csrf @idempotencyKey
            <input type="hidden" name="redirect_to" value="{{ url()->full() }}">
            <div class="modal-header bg-success text-white py-3 px-4">
                <div class="d-flex align-items-center gap-2.5">
                    <span class="p-2 rounded-circle bg-white text-success d-inline-flex align-items-center justify-content-center shadow-sm" style="width: 38px; height: 38px;">
                        <i class="bi bi-journal-arrow-down fs-5"></i>
                    </span>
                    <div>
                        <h5 class="modal-title fw-bold text-white mb-0" id="newRepaymentModalLabel">{{ __('Record Loan Repayment') }}</h5>
                        <div class="text-white-50 small" style="font-size: 0.78rem;">{{ __('Post a new loan installment repayment collection immediately') }}</div>
                    </div>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4">
                <div class="row g-3">
                    <div class="col-12">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Loan Account') }} <span class="text-danger">*</span></label>
                        <select name="loan_id" id="modalLoanId" class="form-select" required data-placeholder="{{ $frequency === 'all' ? __('-- Search & Select Loan Account --') : __('-- Search & Select :freq Loan --', ['freq' => __(ucfirst($frequency))]) }}">
                            <option value=""></option>
                            @if ($frequency === 'all')
                                @php
                                    $groupedLoans = $loanOptions->groupBy(fn ($l) => $l->frequency ?? 'other');
                                @endphp
                                @foreach (['daily' => __('Daily Loans'), 'weekly' => __('Weekly Loans'), 'monthly' => __('Monthly Loans')] as $gKey => $gLabel)
                                    @if (isset($groupedLoans[$gKey]) && $groupedLoans[$gKey]->isNotEmpty())
                                        <optgroup label="{{ $gLabel }}">
                                            @foreach ($groupedLoans[$gKey] as $loan)
                                                <option value="{{ $loan->id }}"
                                                        data-member="{{ $loan->member?->name }} ({{ $loan->member?->member_no }})"
                                                        data-mobile="{{ $loan->member?->mobile ?? '' }}"
                                                        data-outstanding="{{ number_format($loan->outstanding, 2) }}"
                                                        data-installment="{{ (float) $loan->installment_amount }}"
                                                        data-frequency="{{ $loan->frequency }}"
                                                        data-product="{{ $loan->product?->name }}"
                                                        data-area="{{ $loan->area?->name ?? '' }}"
                                                        data-officer="{{ $loan->field_officer_id }}">
                                                    {{ $loan->loan_no }} — {{ $loan->member?->name }} ({{ $loan->product?->name ?? ucfirst($loan->frequency) }} | ৳{{ number_format($loan->installment_amount, 0) }})
                                                </option>
                                            @endforeach
                                        </optgroup>
                                    @endif
                                @endforeach
                            @else
                                @foreach ($loanOptions as $loan)
                                    <option value="{{ $loan->id }}"
                                            data-member="{{ $loan->member?->name }} ({{ $loan->member?->member_no }})"
                                            data-mobile="{{ $loan->member?->mobile ?? '' }}"
                                            data-outstanding="{{ number_format($loan->outstanding, 2) }}"
                                            data-installment="{{ (float) $loan->installment_amount }}"
                                            data-frequency="{{ $loan->frequency }}"
                                            data-product="{{ $loan->product?->name }}"
                                            data-area="{{ $loan->area?->name ?? '' }}"
                                            data-officer="{{ $loan->field_officer_id }}">
                                        {{ $loan->loan_no }} — {{ $loan->member?->name }} ({{ $loan->product?->name ?? ucfirst($loan->frequency) }} | ৳{{ number_format($loan->installment_amount, 0) }})
                                    </option>
                                @endforeach
                            @endif
                        </select>
                    </div>

                    {{-- Dynamic Loan Info Banner --}}
                    <div class="col-12" id="modalLoanInfoBox" style="display: none;">
                        <div class="p-3 rounded-3 border bg-light-subtle d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <div>
                                <div class="fw-bold text-dark fs-6" id="modalLoanMemberName"></div>
                                <div class="text-muted small mt-0.5">
                                    <span class="me-3"><i class="bi bi-geo-alt me-1 text-secondary"></i><span id="modalLoanArea"></span></span>
                                    <span><i class="bi bi-telephone me-1 text-secondary"></i><span id="modalLoanMobile"></span></span>
                                </div>
                            </div>
                            <div class="text-end">
                                <span class="badge bg-success-subtle text-success rounded-pill me-1 text-uppercase fw-semibold" id="modalLoanFreq"></span>
                                <span class="text-muted small d-block mt-1">{{ __('Total Outstanding') }}: <strong class="text-danger fs-6">৳<span id="modalLoanOutstanding">0.00</span></strong></span>
                            </div>
                        </div>
                    </div>

                    <div class="col-md-7">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Installment Amount') }} <span class="text-danger">*</span></label>
                        <div class="input-group">
                            <span class="input-group-text bg-success-subtle text-success fw-bold border-end-0 px-3 fs-5">৳</span>
                            <input type="number" step="0.01" min="0.01" name="amount" id="modalLoanAmount" 
                                   class="form-control form-control-lg fw-bold text-dark border-start-0 ps-1" 
                                   placeholder="0.00" required style="font-size: 1.35rem;">
                        </div>
                        {{-- Quick installment chip --}}
                        <div class="d-flex gap-1.5 flex-wrap mt-2">
                            <span class="text-muted small align-self-center me-1" style="font-size: 0.75rem;">{{ __('Quick') }}:</span>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2 rounded-pill" id="quickLoanInstallmentBtn" style="display: none; font-size: 0.78rem;">
                                {{ __('Fill Installment') }} (<span id="quickLoanInstallmentVal">0</span>)
                            </button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-loan-chip" data-amount="500" style="font-size: 0.78rem;">+500</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-loan-chip" data-amount="1000" style="font-size: 0.78rem;">+1,000</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-loan-chip" data-amount="2000" style="font-size: 0.78rem;">+2,000</button>
                            <button type="button" class="btn btn-outline-primary btn-sm py-0 px-2 rounded-pill quick-loan-chip" data-amount="5000" style="font-size: 0.78rem;">+5,000</button>
                        </div>
                    </div>

                    <div class="col-md-5">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Collection Date') }} <span class="text-danger">*</span></label>
                        <input type="date" name="collection_date" class="form-control form-control-lg text-dark" value="{{ date('Y-m-d') }}" required>
                    </div>

                    <div class="col-md-6" id="modalLoanFundWrapper" style="display: none;">
                        <label class="form-label fw-semibold text-dark small mb-1">{{ __('Welfare Fund') }} (৳)</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light text-muted border-end-0">৳</span>
                            <input type="number" step="0.01" min="0" name="fund_amount" id="modalLoanFund" class="form-control border-start-0 ps-1" value="100.00">
                        </div>
                        <div class="form-text text-muted" style="font-size: 0.75rem;">{{ __('Auto-set to ৳100 for monthly loan installments') }}</div>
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
                            <select name="field_officer_id" id="modalLoanOfficer" class="form-select">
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
                <button type="submit" class="btn btn-success fw-bold rounded-pill px-4 shadow-sm" id="btnSubmitRepayment">
                    <i class="bi bi-check-circle-fill me-1"></i> {{ __('Save Repayment') }}
                </button>
            </div>
        </form>
    </div>
</div>

@push('scripts')
<script>
    (function () {
        // Select2 & Modal Handler for New Repayment
        const $repayModal = $('#newRepaymentModal');
        const $loanSelect = $('#modalLoanId');
        let currentInstallment = 0;

        $repayModal.on('shown.bs.modal', function () {
            if (!$loanSelect.hasClass('select2-hidden-accessible')) {
                $loanSelect.select2({
                    theme: 'bootstrap-5',
                    dropdownParent: $repayModal,
                    width: '100%',
                    placeholder: $loanSelect.data('placeholder') || '{{ __('-- Select Loan Account --') }}',
                    allowClear: true
                });
            }
            $loanSelect.select2('open');
        });

        $repayModal.on('hidden.bs.modal', function () {
            if ($loanSelect.hasClass('select2-hidden-accessible')) {
                $loanSelect.val('').trigger('change');
            }
            $('#modalLoanInfoBox').hide();
            $('#modalLoanAmount').val('');
            $('#quickLoanInstallmentBtn').hide();
            $('#modalLoanFundWrapper').hide();
            currentInstallment = 0;
        });

        function handleLoanChange() {
            const opt = $loanSelect.find(':selected')[0];
            if (!opt || !opt.value) {
                $('#modalLoanInfoBox').hide();
                $('#quickLoanInstallmentBtn').hide();
                $('#modalLoanFundWrapper').hide();
                currentInstallment = 0;
                return;
            }

            const member = opt.dataset.member || '';
            const mobile = opt.dataset.mobile || '—';
            const outstanding = opt.dataset.outstanding || '0.00';
            const installment = parseFloat(opt.dataset.installment) || 0;
            const freq = opt.dataset.frequency || '';
            const area = opt.dataset.area || '—';
            const officer = opt.dataset.officer || '';

            currentInstallment = installment;

            $('#modalLoanMemberName').text(member);
            $('#modalLoanArea').text(area);
            $('#modalLoanMobile').text(mobile);
            $('#modalLoanOutstanding').text(outstanding);
            $('#modalLoanFreq').text(freq);
            $('#modalLoanInfoBox').slideDown(150);

            if (installment > 0) {
                $('#quickLoanInstallmentVal').text('৳' + Math.round(installment));
                $('#quickLoanInstallmentBtn').show();
                if (!$('#modalLoanAmount').val() || parseFloat($('#modalLoanAmount').val()) === 0) {
                    $('#modalLoanAmount').val(installment);
                }
            } else {
                $('#quickLoanInstallmentBtn').hide();
            }

            if (freq === 'monthly') {
                $('#modalLoanFundWrapper').slideDown(150);
                if (!$('#modalLoanFund').val() || parseFloat($('#modalLoanFund').val()) === 0) {
                    $('#modalLoanFund').val('100.00');
                }
            } else {
                $('#modalLoanFundWrapper').slideUp(150);
            }

            if (officer && $('#modalLoanOfficer').length) {
                $('#modalLoanOfficer').val(officer);
            }
        }

        $loanSelect.on('select2:select change', handleLoanChange);

        // Quick amount buttons
        if (quickInstallmentBtn) {
            quickInstallmentBtn.addEventListener('click', function () {
                if (currentInstallment > 0) {
                    amountInput.value = currentInstallment;
                }
            });
        }

        document.querySelectorAll('.quick-loan-chip').forEach(btn => {
            btn.addEventListener('click', function () {
                const addNum = parseFloat(this.dataset.amount) || 0;
                const curNum = parseFloat(amountInput.value) || 0;
                amountInput.value = (curNum === 0) ? addNum : (curNum + addNum);
            });
        });

        // Edit Modal Handler
        const form = document.getElementById('editLoanForm');
        if (form) {
            document.querySelectorAll('.edit-loan-btn').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    form.action = btn.dataset.action;
                    document.getElementById('editLoanTxnNo').value = btn.dataset.txnNo;
                    document.getElementById('editLoanAmount').value = btn.dataset.amount;
                    document.getElementById('editLoanFund').value = btn.dataset.fund || 0;
                    document.getElementById('editLoanDate').value = btn.dataset.date;
                    document.getElementById('editLoanOfficer').value = btn.dataset.officer || '';
                    document.getElementById('editLoanNotes').value = btn.dataset.notes || '';
                });
            });
        }

        // SweetAlert Delete Confirmation
        document.querySelectorAll('.delete-loan-btn').forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                e.preventDefault();
                const form = this.closest('form');
                const txnNo = this.dataset.txnNo;
                const member = this.dataset.member ? `for <strong>${this.dataset.member}</strong>` : '';
                const amount = this.dataset.amount;

                Swal.fire({
                    title: '{{ __('Delete Loan Repayment?') }}',
                    html: `Are you sure you want to delete repayment <strong>${txnNo}</strong> ${member} of <strong>${amount}</strong>?<br><br><span class="text-danger small"><i class="bi bi-exclamation-triangle-fill me-1"></i>{{ __('The repayment will be removed, loan schedule balances restored, and linked cash register updated.') }}</span>`,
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
