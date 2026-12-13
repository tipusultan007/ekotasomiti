@extends('layouts.app')

@section('title', __('Loan Accounts List'))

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
            <span class="p-2 rounded-3 bg-success-subtle text-success d-inline-flex align-items-center justify-content-center" style="width: 36px; height: 36px;">
                <i class="bi bi-cash-stack fs-5"></i>
            </span>
            <span>{{ __('Loan Accounts List') }}</span>
        </h4>
        <div class="text-muted small">{{ __('Manage all member loan accounts, track disbursements, installments, and outstanding balances') }}</div>
    </div>
    <div class="d-flex align-items-center gap-2 flex-wrap">
        @can('manage loan applications')
            <a href="{{ route('loans.applications.index') }}" class="btn btn-outline-primary btn-sm rounded-pill px-3 fw-semibold">
                <i class="bi bi-file-earmark-text me-1"></i>{{ __('Applications') }}
            </a>
        @endcan
        <a href="{{ route('loans.applications.create') }}" class="btn btn-primary btn-sm rounded-pill px-3 fw-semibold shadow-sm">
            <i class="bi bi-plus-lg me-1"></i>{{ __('New Application') }}
        </a>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-md-4">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #3b82f6 !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Active Loans') }}</span>
                    <span class="badge bg-primary-subtle text-primary rounded-pill px-2 py-1"><i class="bi bi-credit-card"></i></span>
                </div>
                <div class="fs-4 fw-bold text-dark">{{ $stats['totalDisbursed'] }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Disbursed and active') }}</div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #ef4444 !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Total Outstanding') }}</span>
                    <span class="badge bg-danger-subtle text-danger rounded-pill px-2 py-1"><i class="bi bi-cash"></i></span>
                </div>
                <div class="fs-4 fw-bold text-danger">৳{{ number_format($stats['totalOutstanding'], 2) }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Remaining balance') }}</div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card shadow-sm border-0 h-100" style="border-radius: 14px; border-left: 4px solid #f59e0b !important;">
            <div class="card-body p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="text-muted small fw-semibold">{{ __('Overdue Loans') }}</span>
                    <span class="badge bg-warning-subtle text-warning rounded-pill px-2 py-1"><i class="bi bi-exclamation-triangle"></i></span>
                </div>
                <div class="fs-4 fw-bold text-warning">{{ $stats['totalOverdue'] }}</div>
                <div class="text-muted small" style="font-size: 0.75rem;">{{ __('Requires collection follow-up') }}</div>
            </div>
        </div>
    </div>
</div>

{{-- SEARCH & FILTER FORM --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px;">
    <div class="card-body p-3 p-md-4">
        <form method="GET" action="{{ route('loans.index') }}">
            <div class="row g-2 align-items-end">
                <div class="col-12 col-sm-6 col-md-3">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Search') }}</label>
                    <div class="input-group input-group-sm">
                        <span class="input-group-text bg-light border-end-0"><i class="bi bi-search"></i></span>
                        <input type="text" name="search" class="form-control border-start-0" placeholder="{{ __('Account No, Name, Mobile...') }}" value="{{ request('search') }}">
                    </div>
                </div>
                <div class="col-6 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Frequency') }}</label>
                    <select name="frequency" class="form-select form-select-sm">
                        <option value="">{{ __('All Frequencies') }}</option>
                        <option value="daily" @selected(request('frequency') === 'daily')>{{ __('Daily Loan') }}</option>
                        <option value="weekly" @selected(request('frequency') === 'weekly')>{{ __('Weekly Loan') }}</option>
                        <option value="monthly" @selected(request('frequency') === 'monthly')>{{ __('Monthly Loan') }}</option>
                    </select>
                </div>
                <div class="col-6 col-sm-6 col-md-2">
                    <label class="form-label text-muted small fw-semibold mb-1">{{ __('Product') }}</label>
                    <select name="product_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Products') }}</option>
                        @foreach ($products as $product)
                            <option value="{{ $product->id }}" @selected(request('product_id') == $product->id)>{{ $product->name }}</option>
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
                        <option value="disbursed" @selected(request('status') === 'disbursed')>{{ __('Disbursed') }}</option>
                        <option value="overdue" @selected(request('status') === 'overdue')>{{ __('Overdue') }}</option>
                    </select>
                </div>
                <div class="col-12 col-sm-6 col-md-1 d-flex gap-1">
                    <button type="submit" class="btn btn-primary btn-sm w-100 fw-semibold" title="{{ __('Apply Filters') }}">
                        <i class="bi bi-funnel-fill"></i>
                    </button>
                    @if (request()->hasAny(['search', 'frequency', 'product_id', 'area_id', 'status', 'field_officer_id']))
                        <a href="{{ route('loans.index') }}" class="btn btn-outline-secondary btn-sm" title="{{ __('Reset') }}">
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
        <div class="table-responsive" style="min-height: 220px;">
            <table class="table table-hover align-middle mb-0">
            <thead>
                <tr><th>{{ __('Account No') }}</th><th>{{ __('Member') }}</th><th>{{ __('Product') }}</th><th class="text-end">{{ __('Principal') }}</th><th class="text-end text-primary">{{ __('Installment') }}</th><th class="text-end">{{ __('Outstanding') }}</th><th>{{ __('Due Date') }}</th><th>{{ __('Status') }}</th><th class="text-end">{{ __('Actions') }}</th></tr>
            </thead>
            <tbody>
                @forelse ($loans as $loan)
                    <tr>
                        <td class="fw-semibold">
                            <a href="{{ route('loans.show', $loan) }}" class="text-primary text-decoration-none">
                                <i class="bi bi-credit-card me-1 text-muted"></i>{{ $loan->account_no }}
                            </a>
                        </td>
                        <td><a href="{{ route('members.show', $loan->member) }}">{{ $loan->member->name }}</a></td>
                        <td>
                            @php
                                $freq = strtolower($loan->product->frequency ?? '');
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
                                    default => 'bi-credit-card',
                                };
                                $customStyle = $freq === 'monthly' ? 'background-color: #f3e8ff !important; color: #7e22ce !important; border-color: #e9d5ff !important;' : '';
                            @endphp
                            <span class="badge {{ $badgeClass }} rounded-pill px-2.5 py-1 fw-medium" style="font-size: 0.78rem; {{ $customStyle }}">
                                <i class="bi {{ $badgeIcon }} me-1"></i>{{ __($loan->product->name) }}
                            </span>
                        </td>
                        <td class="amount">৳{{ number_format($loan->principal_amount, 2) }}</td>
                        <td class="amount fw-bold text-primary">৳{{ number_format($loan->installment_amount, 2) }}</td>
                        <td class="amount fw-semibold {{ $loan->status === 'overdue' ? 'text-danger' : '' }}">৳{{ number_format($loan->outstanding, 2) }}</td>
                        <td>{{ $loan->schedules?->first(fn ($s) => in_array($s->status, ['due', 'partial', 'overdue']))?->due_date?->format('d-m-Y') }}</td>
                        <td><span class="badge {{ match($loan->status) { 'completed' => 'bg-success-subtle text-success', 'overdue' => 'bg-danger-subtle text-danger', 'active' => 'bg-info-subtle text-info', 'written_off' => 'bg-dark-subtle text-dark', default => 'bg-secondary-subtle text-secondary' } }}">{{ __(ucfirst($loan->status)) }}</span></td>
                        <td class="text-end">
                            <div class="dropdown">
                                <button class="btn btn-sm btn-light border dropdown-toggle dropdown-toggle-no-caret px-2" type="button" data-bs-toggle="dropdown" aria-expanded="false" title="{{ __('Actions') }}">
                                    <i class="bi bi-three-dots-vertical"></i>
                                </button>
                                <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0 py-2" style="min-width: 180px; border-radius: 12px; box-shadow: 0 10px 25px -5px rgba(0,0,0,0.1), 0 8px 10px -6px rgba(0,0,0,0.1) !important;">
                                    <li>
                                        <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('loans.show', $loan) }}">
                                            <i class="bi bi-eye text-primary"></i>
                                            <span>{{ __('View Details') }}</span>
                                        </a>
                                    </li>
                                    @if (in_array($loan->status, ['disbursed', 'active', 'overdue']))
                                        <li>
                                            <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('loans.repay', $loan) }}">
                                                <i class="bi bi-cash-stack text-success"></i>
                                                <span>{{ __('Collect Repayment') }}</span>
                                            </a>
                                        </li>
                                    @endif
                                    @can('update', $loan)
                                        <li>
                                            <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('loans.edit', $loan) }}">
                                                <i class="bi bi-pencil text-secondary"></i>
                                                <span>{{ __('Edit Loan') }}</span>
                                            </a>
                                        </li>
                                    @endcan
                                    @can('writeOff', $loan)
                                        @if (in_array($loan->status, ['disbursed', 'active', 'overdue']))
                                            <li>
                                                <a class="dropdown-item d-flex align-items-center gap-2 py-2 text-dark" href="{{ route('loans.show', $loan) }}#write-off">
                                                    <i class="bi bi-x-octagon text-warning"></i>
                                                    <span>{{ __('Write Off') }}</span>
                                                </a>
                                            </li>
                                        @endif
                                    @endcan
                                    @can('delete', $loan)
                                        <li><hr class="dropdown-divider my-1"></li>
                                        <li>
                                            <form method="POST" action="{{ route('loans.destroy', $loan) }}"
                                                  data-confirm="{{ __('Delete loan :no permanently? This will remove all associated schedules, repayments, disbursements, and adjust cash books.', ['no' => $loan->account_no]) }}">
                                                @csrf
                                                @method('DELETE')
                                                <button type="submit" class="dropdown-item d-flex align-items-center gap-2 py-2 text-danger">
                                                    <i class="bi bi-trash"></i>
                                                    <span>{{ __('Delete Loan') }}</span>
                                                </button>
                                            </form>
                                        </li>
                                    @endcan
                                </ul>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="8" class="text-center text-muted py-4">{{ __('No active loans found.') }}</td></tr>
                @endforelse
            </tbody>
        </table>
        </div>
    </div>
</div>

{{ $loans->links() }}
@endsection