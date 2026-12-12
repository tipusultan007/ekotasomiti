@extends('layouts.app')

@section('title', __('Activity Log') . ' — ' . __('Edits & Deletions'))

@push('styles')
<style>
    .audit-stat-card {
        background: #ffffff;
        border-radius: 14px;
        border: 1px solid #e2e8f0;
        padding: 18px 20px;
        box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
        transition: transform 0.15s ease, box-shadow 0.15s ease;
    }
    .audit-stat-card:hover {
        box-shadow: 0 6px 16px rgba(0, 0, 0, 0.06);
    }
    .audit-avatar {
        width: 36px;
        height: 36px;
        border-radius: 10px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: 700;
        font-size: 0.9rem;
        flex-shrink: 0;
    }
    .audit-badge-edit {
        background-color: #fef3c7;
        color: #92400e;
        border: 1px solid #fde68a;
        font-weight: 600;
        padding: 4px 10px;
        border-radius: 20px;
        font-size: 0.78rem;
        display: inline-flex;
        align-items: center;
        gap: 4px;
    }
    .audit-badge-delete {
        background-color: #fee2e2;
        color: #991b1b;
        border: 1px solid #fecaca;
        font-weight: 600;
        padding: 4px 10px;
        border-radius: 20px;
        font-size: 0.78rem;
        display: inline-flex;
        align-items: center;
        gap: 4px;
    }
    .audit-diff-pill {
        background: #f8fafc;
        border: 1px solid #e2e8f0;
        border-radius: 6px;
        padding: 2px 8px;
        font-size: 0.75rem;
        display: inline-flex;
        align-items: center;
        gap: 4px;
    }
    .audit-table th {
        font-weight: 600;
        font-size: 0.78rem;
        text-transform: uppercase;
        letter-spacing: 0.03em;
        color: #64748b;
        background-color: #f8fafc;
        border-bottom: 1px solid #e2e8f0;
        padding: 12px 14px;
    }
    .audit-table td {
        padding: 12px 14px;
        vertical-align: middle;
        font-size: 0.85rem;
        border-bottom: 1px solid #f1f5f9;
    }
    .diff-table th {
        background-color: #f8fafc;
        font-size: 0.75rem;
        font-weight: 600;
        text-transform: uppercase;
    }
    .diff-table td {
        font-size: 0.83rem;
        font-family: SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace;
    }
</style>
@endpush

@section('content')
{{-- Page Header --}}
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center gap-3 mb-4">
    <div>
        <h4 class="mb-1 fw-bold text-dark d-flex align-items-center gap-2">
            <span class="p-2 rounded-3 bg-primary-subtle text-primary d-inline-flex align-items-center justify-content-center" style="width: 38px; height: 38px;">
                <i class="bi bi-shield-check fs-5"></i>
            </span>
            <span>{{ __('Activity Log') }}</span>
        </h4>
        <div class="text-muted small">
            {{ __('Audit trail for all record modifications and deletions across the system') }} ({{ __('তথ্য সম্পাদনা ও মুছে ফেলার অডিট হিস্টোরি') }})
        </div>
    </div>
    <div class="d-flex align-items-center gap-2">
        <span class="badge bg-white text-secondary border shadow-xs px-3 py-2 rounded-pill small">
            <i class="bi bi-eye text-primary me-1"></i>{{ __('Monitored Actions') }}: <strong>{{ __('Edit & Delete Only') }}</strong>
        </span>
    </div>
</div>

{{-- Top KPI Cards --}}
<div class="row g-3 mb-4">
    <div class="col-12 col-md-4">
        <div class="audit-stat-card border-start border-4 border-primary">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small fw-semibold text-uppercase">{{ __('Total Activities') }}</div>
                    <div class="fs-3 fw-bold text-dark mt-1">{{ number_format($totalEdits + $totalDeletes) }}</div>
                    <div class="text-muted small mt-1" style="font-size: 0.75rem;">{{ __('Edits & deletions combined') }}</div>
                </div>
                <div class="p-3 rounded-circle bg-primary-subtle text-primary">
                    <i class="bi bi-journal-check fs-3"></i>
                </div>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="audit-stat-card border-start border-4 border-warning">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small fw-semibold text-uppercase">{{ __('Total Edits') }}</div>
                    <div class="fs-3 fw-bold text-warning mt-1">{{ number_format($totalEdits) }}</div>
                    <div class="text-muted small mt-1" style="font-size: 0.75rem;">{{ __('Modified records and reversed transactions') }}</div>
                </div>
                <div class="p-3 rounded-circle bg-warning-subtle text-warning">
                    <i class="bi bi-pencil-square fs-3"></i>
                </div>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="audit-stat-card border-start border-4 border-danger">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small fw-semibold text-uppercase">{{ __('Total Deletes') }}</div>
                    <div class="fs-3 fw-bold text-danger mt-1">{{ number_format($totalDeletes) }}</div>
                    <div class="text-muted small mt-1" style="font-size: 0.75rem;">{{ __('Permanently removed entries') }}</div>
                </div>
                <div class="p-3 rounded-circle bg-danger-subtle text-danger">
                    <i class="bi bi-trash3 fs-3"></i>
                </div>
            </div>
        </div>
    </div>
</div>

{{-- Filters Card --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important;">
    <div class="card-body p-3">
        <form method="GET" action="{{ route('audit.index') }}" class="row g-2 align-items-end">
            <div class="col-6 col-md-2">
                <label class="form-label small fw-semibold text-secondary mb-1">{{ __('Action') }}</label>
                <select name="type" class="form-select form-select-sm">
                    <option value="">{{ __('All (Edit & Delete)') }}</option>
                    <option value="edit" @selected(request('type') === 'edit')>{{ __('Edits Only') }} ({{ __('সম্পাদনা') }})</option>
                    <option value="delete" @selected(request('type') === 'delete')>{{ __('Deletes Only') }} ({{ __('মুছে ফেলা') }})</option>
                </select>
            </div>
            <div class="col-6 col-md-2">
                <label class="form-label small fw-semibold text-secondary mb-1">{{ __('Module') }}</label>
                <select name="model" class="form-select form-select-sm">
                    <option value="">{{ __('All Modules') }}</option>
                    <option value="SavingsTransaction" @selected(request('model') === 'SavingsTransaction')>{{ __('Savings Collection') }}</option>
                    <option value="LoanTransaction" @selected(request('model') === 'LoanTransaction')>{{ __('Loan Collection') }}</option>
                    <option value="Member" @selected(request('model') === 'Member')>{{ __('Member') }}</option>
                    <option value="Loan" @selected(request('model') === 'Loan')>{{ __('Loan') }}</option>
                    <option value="SavingsAccount" @selected(request('model') === 'SavingsAccount')>{{ __('Savings Account') }}</option>
                    <option value="Area" @selected(request('model') === 'Area')>{{ __('Area') }}</option>
                    <option value="User" @selected(request('model') === 'User')>{{ __('User') }}</option>
                    <option value="Expense" @selected(request('model') === 'Expense')>{{ __('Expense') }}</option>
                    <option value="Income" @selected(request('model') === 'Income')>{{ __('Income') }}</option>
                    <option value="Fund" @selected(request('model') === 'Fund')>{{ __('Fund') }}</option>
                </select>
            </div>
            <div class="col-6 col-md-2">
                <label class="form-label small fw-semibold text-secondary mb-1">{{ __('User / Officer') }}</label>
                <select name="user_id" class="form-select form-select-sm">
                    <option value="">{{ __('All Users') }}</option>
                    @foreach ($users as $u)
                        <option value="{{ $u->id }}" @selected(request('user_id') == $u->id)>{{ $u->name }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-6 col-md-2">
                <label class="form-label small fw-semibold text-secondary mb-1">{{ __('Date From') }}</label>
                <input type="date" name="date_from" class="form-control form-control-sm" value="{{ request('date_from') }}">
            </div>
            <div class="col-6 col-md-2">
                <label class="form-label small fw-semibold text-secondary mb-1">{{ __('Date To') }}</label>
                <input type="date" name="date_to" class="form-control form-control-sm" value="{{ request('date_to') }}">
            </div>
            <div class="col-6 col-md-2 d-flex gap-1">
                <button type="submit" class="btn btn-primary btn-sm flex-grow-1 fw-semibold">
                    <i class="bi bi-filter me-1"></i>{{ __('Filter') }}
                </button>
                @if (request()->hasAny(['type', 'model', 'user_id', 'date_from', 'date_to', 'search']))
                    <a href="{{ route('audit.index') }}" class="btn btn-outline-secondary btn-sm" title="{{ __('Clear Filters') }}">
                        <i class="bi bi-x-circle"></i>
                    </a>
                @endif
            </div>
        </form>
    </div>
</div>

{{-- Activities Table Card --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 14px; border: 1px solid #e2e8f0 !important; overflow: hidden;">
    <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
        <h6 class="mb-0 fw-bold text-dark d-flex align-items-center gap-2">
            <i class="bi bi-clock-history text-primary"></i>
            <span>{{ __('Activity Records') }}</span>
        </h6>
        <span class="badge bg-light text-dark border px-2 py-1">{{ $logs->total() }} {{ __('Total') }}</span>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table audit-table mb-0">
                <thead>
                    <tr>
                        <th style="min-width: 150px;">{{ __('Time & Date') }}</th>
                        <th style="min-width: 170px;">{{ __('Operator') }}</th>
                        <th style="min-width: 100px;" class="text-center">{{ __('Action') }}</th>
                        <th style="min-width: 140px;">{{ __('Module') }}</th>
                        <th style="min-width: 180px;">{{ __('Target Record') }}</th>
                        <th style="min-width: 220px;">{{ __('Changes Summary') }}</th>
                        <th style="min-width: 110px;" class="text-center">{{ __('IP Address') }}</th>
                        <th style="min-width: 90px;" class="text-end">{{ __('Details') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($logs as $log)
                        @php
                            $diff = $log->diff;
                            $isDelete = ($log->operation_type === 'delete');
                        @endphp
                        <tr>
                            {{-- Time & Date --}}
                            <td>
                                <div class="fw-bold text-dark">{{ $log->created_at->format('d M Y') }}</div>
                                <div class="text-muted" style="font-size: 0.74rem;">
                                    <i class="bi bi-clock me-1"></i>{{ $log->created_at->format('h:i:s A') }}
                                    <span class="ms-1 text-secondary">({{ $log->created_at->diffForHumans() }})</span>
                                </div>
                            </td>

                            {{-- Operator --}}
                            <td>
                                <div class="d-flex align-items-center gap-2">
                                    <div class="audit-avatar bg-primary-subtle text-primary border border-primary-subtle">
                                        {{ strtoupper(substr($log->user?->name ?? 'S', 0, 1)) }}
                                    </div>
                                    <div class="min-w-0">
                                        <div class="fw-semibold text-dark text-truncate" style="max-width: 140px;">
                                            {{ $log->user?->name ?? __('System') }}
                                        </div>
                                        @if ($log->user?->roles->first())
                                            <span class="badge bg-light text-secondary border" style="font-size: 0.68rem;">
                                                {{ ucfirst(str_replace('_', ' ', $log->user->roles->first()->name)) }}
                                            </span>
                                        @endif
                                    </div>
                                </div>
                            </td>

                            {{-- Action --}}
                            <td class="text-center">
                                @if ($isDelete)
                                    <span class="audit-badge-delete">
                                        <i class="bi bi-trash3-fill"></i>{{ __('Deleted') }}
                                    </span>
                                @else
                                    <span class="audit-badge-edit">
                                        <i class="bi bi-pencil-square"></i>{{ __('Edited') }}
                                    </span>
                                @endif
                            </td>

                            {{-- Module --}}
                            <td>
                                <span class="badge bg-light text-dark border px-2 py-1 fw-semibold">
                                    {{ $log->module_name }}
                                </span>
                            </td>

                            {{-- Target Record --}}
                            <td>
                                <div class="fw-bold text-dark font-monospace small text-truncate" style="max-width: 190px;">
                                    {{ $log->entity_label }}
                                </div>
                                @if ($log->model_id)
                                    <div class="text-muted" style="font-size: 0.72rem;">ID: #{{ $log->model_id }}</div>
                                @endif
                            </td>

                            {{-- Changes Summary --}}
                            <td>
                                @if ($isDelete)
                                    <span class="text-danger small fw-semibold">
                                        <i class="bi bi-x-circle me-1"></i>{{ __('Permanently Deleted') }}
                                    </span>
                                @elseif (!empty($diff))
                                    <div class="d-flex flex-wrap gap-1 align-items-center">
                                        @php $shown = 0; @endphp
                                        @foreach ($diff as $k => $vals)
                                            @if ($shown < 2)
                                                <span class="audit-diff-pill">
                                                    <span class="fw-bold text-secondary">{{ ucfirst(str_replace('_', ' ', $k)) }}:</span>
                                                    @if (($vals['old'] ?? '—') !== '—')
                                                        <span class="text-danger text-decoration-line-through">{{ Str::limit((string) (is_array($vals['old']) ? json_encode($vals['old']) : $vals['old']), 12) }}</span>
                                                        <i class="bi bi-arrow-right text-muted" style="font-size: 0.65rem;"></i>
                                                    @endif
                                                    <span class="text-success fw-bold">{{ Str::limit((string) (is_array($vals['new'] ?? null) ? json_encode($vals['new']) : ($vals['new'] ?? '—')), 14) }}</span>
                                                </span>
                                                @php $shown++; @endphp
                                            @endif
                                        @endforeach
                                        @if (count($diff) > 2)
                                            <span class="badge bg-secondary-subtle text-secondary small px-1.5" style="font-size: 0.7rem;">
                                                +{{ count($diff) - 2 }} {{ __('more') }}
                                            </span>
                                        @endif
                                    </div>
                                @else
                                    <span class="text-muted small">{{ __('Record updated') }}</span>
                                @endif
                            </td>

                            {{-- IP Address --}}
                            <td class="text-center">
                                <span class="font-monospace text-muted small bg-light px-2 py-1 rounded border" style="font-size: 0.72rem;">
                                    {{ $log->ip_address ?? '—' }}
                                </span>
                            </td>

                            {{-- Details Button --}}
                            <td class="text-end">
                                <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3 py-1" data-bs-toggle="modal" data-bs-target="#modalLogDetails{{ $log->id }}">
                                    <i class="bi bi-eye me-1"></i>{{ __('View') }}
                                </button>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center text-muted py-5">
                                <div class="py-4">
                                    <div class="p-3 rounded-circle bg-light d-inline-flex align-items-center justify-content-center mb-3 border">
                                        <i class="bi bi-journal-x fs-2 text-muted"></i>
                                    </div>
                                    <h6 class="fw-bold text-dark mb-1">{{ __('No Activity Logs Found') }}</h6>
                                    <p class="small text-muted mb-0">{{ __('Only edit and delete actions are tracked in this activity log.') }}</p>
                                </div>
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if ($logs->hasPages())
        <div class="card-footer bg-white border-top py-3">
            {{ $logs->links() }}
        </div>
    @endif
</div>

{{-- MODALS SECTION (Rendered safely outside the table to prevent HTML layout distortion) --}}
@foreach ($logs as $log)
    @php
        $diff = $log->diff;
        $isDelete = ($log->operation_type === 'delete');
    @endphp
    <div class="modal fade" id="modalLogDetails{{ $log->id }}" tabindex="-1" aria-labelledby="modalLabel{{ $log->id }}" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content border-0 shadow-lg" style="border-radius: 16px; overflow: hidden;">
                <div class="modal-header border-bottom py-3 px-4 bg-white">
                    <div class="d-flex align-items-center gap-2">
                        @if ($isDelete)
                            <div class="p-2 rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center" style="width: 38px; height: 38px;">
                                <i class="bi bi-trash3-fill fs-5"></i>
                            </div>
                            <div>
                                <h6 class="modal-title fw-bold text-danger mb-0" id="modalLabel{{ $log->id }}">{{ __('Deleted Record Details') }}</h6>
                                <div class="text-muted" style="font-size: 0.75rem;">Log #{{ $log->id }} &bull; {{ $log->module_name }}</div>
                            </div>
                        @else
                            <div class="p-2 rounded-circle bg-warning-subtle text-warning d-flex align-items-center justify-content-center" style="width: 38px; height: 38px;">
                                <i class="bi bi-pencil-square fs-5"></i>
                            </div>
                            <div>
                                <h6 class="modal-title fw-bold text-dark mb-0" id="modalLabel{{ $log->id }}">{{ __('Changes Detail') }}</h6>
                                <div class="text-muted" style="font-size: 0.75rem;">Log #{{ $log->id }} &bull; {{ $log->module_name }}</div>
                            </div>
                        @endif
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body p-4">
                    {{-- Summary strip --}}
                    <div class="row g-2 p-3 bg-light rounded-3 border mb-3">
                        <div class="col-6 col-md-3">
                            <span class="text-muted d-block small" style="font-size: 0.75rem;">{{ __('Operator') }}:</span>
                            <strong class="text-dark small">{{ $log->user?->name ?? __('System') }}</strong>
                        </div>
                        <div class="col-6 col-md-3">
                            <span class="text-muted d-block small" style="font-size: 0.75rem;">{{ __('Module') }}:</span>
                            <span class="badge bg-white text-dark border small">{{ $log->module_name }}</span>
                        </div>
                        <div class="col-6 col-md-3">
                            <span class="text-muted d-block small" style="font-size: 0.75rem;">{{ __('Target Record') }}:</span>
                            <strong class="text-dark small font-monospace">{{ $log->entity_label }}</strong>
                        </div>
                        <div class="col-6 col-md-3">
                            <span class="text-muted d-block small" style="font-size: 0.75rem;">{{ __('Date & Time') }}:</span>
                            <strong class="text-dark small">{{ $log->created_at->format('d M Y, h:i A') }}</strong>
                        </div>
                    </div>

                    {{-- Data Diff Table --}}
                    @if ($isDelete)
                        <h6 class="fw-bold text-danger mb-2 small text-uppercase">
                            <i class="bi bi-database me-1"></i>{{ __('Full Data of Deleted Record') }}
                        </h6>
                        <div class="table-responsive border rounded-3" style="max-height: 380px;">
                            <table class="table table-sm diff-table table-hover table-striped mb-0">
                                <thead>
                                    <tr>
                                        <th style="width: 35%;">{{ __('Field') }}</th>
                                        <th>{{ __('Recorded Value') }}</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    @foreach ($diff as $k => $val)
                                        <tr>
                                            <td class="fw-semibold text-secondary">{{ $k }}</td>
                                            <td class="text-dark">{{ is_array($val) ? json_encode($val) : ($val ?? '—') }}</td>
                                        </tr>
                                    @endforeach
                                </tbody>
                            </table>
                        </div>
                    @else
                        <h6 class="fw-bold text-dark mb-2 small text-uppercase d-flex justify-content-between align-items-center">
                            <span><i class="bi bi-arrow-left-right me-1 text-primary"></i>{{ __('Modified Fields Comparison') }}</span>
                            <span class="badge bg-light text-secondary border fw-normal">{{ count($diff) }} {{ __('field(s) changed') }}</span>
                        </h6>
                        <div class="table-responsive border rounded-3" style="max-height: 380px;">
                            <table class="table table-sm diff-table align-middle mb-0">
                                <thead>
                                    <tr>
                                        <th style="width: 28%;">{{ __('Field') }}</th>
                                        <th style="width: 36%;" class="text-danger bg-danger-subtle bg-opacity-10">{{ __('Old Value (Before)') }}</th>
                                        <th style="width: 36%;" class="text-success bg-success-subtle bg-opacity-10">{{ __('New Value (After)') }}</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    @forelse ($diff as $k => $vals)
                                        <tr>
                                            <td class="fw-semibold text-secondary">{{ $k }}</td>
                                            <td class="text-danger bg-danger-subtle bg-opacity-10">
                                                <span class="text-decoration-line-through">{{ is_array($vals['old'] ?? null) ? json_encode($vals['old']) : ($vals['old'] ?? '—') }}</span>
                                            </td>
                                            <td class="text-success bg-success-subtle bg-opacity-10 fw-bold">
                                                {{ is_array($vals['new'] ?? null) ? json_encode($vals['new']) : ($vals['new'] ?? '—') }}
                                            </td>
                                        </tr>
                                    @empty
                                        <tr>
                                            <td colspan="3" class="text-center text-muted py-3">{{ __('No specific field changes captured.') }}</td>
                                        </tr>
                                    @endforelse
                                </tbody>
                            </table>
                        </div>
                    @endif

                    {{-- Technical audit footprint footer --}}
                    <div class="d-flex flex-wrap justify-content-between align-items-center mt-3 pt-2 text-muted" style="font-size: 0.72rem;">
                        <span><i class="bi bi-hdd-network me-1"></i>IP Address: <strong>{{ $log->ip_address ?? '—' }}</strong></span>
                        <span class="text-truncate" style="max-width: 350px;" title="{{ $log->user_agent }}"><i class="bi bi-browser-chrome me-1"></i>{{ $log->user_agent ?? '—' }}</span>
                    </div>
                </div>

                <div class="modal-footer border-top py-2 px-4 bg-light">
                    <button type="button" class="btn btn-secondary btn-sm px-3" data-bs-dismiss="modal">{{ __('Close') }}</button>
                </div>
            </div>
        </div>
    </div>
@endforeach

@endsection
