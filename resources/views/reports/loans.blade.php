@extends('layouts.app')

@section('title', __('Loan Report'))

@push('styles')
<style>
    .report-card {
        border: 1px solid rgba(0, 0, 0, 0.08);
        border-radius: 10px;
        transition: transform 0.15s ease, box-shadow 0.15s ease;
    }
    .report-card:hover {
        box-shadow: 0 4px 12px rgba(0,0,0,0.06);
    }
    .date-preset-btn {
        padding: 0.25rem 0.65rem;
        font-size: 0.8rem;
        border-radius: 20px;
    }
    .print-only {
        display: none;
    }

    @media print {
        .no-print, .sidebar, .topbar, .btn, .card-header .btn, nav {
            display: none !important;
        }
        .main {
            margin-left: 0 !important;
            padding: 0 !important;
        }
        .page {
            padding: 0 !important;
        }
        body {
            background: #fff !important;
            color: #000 !important;
            font-size: 11pt !important;
        }
        .print-only {
            display: block !important;
        }
        .report-header {
            border-bottom: 2px solid #222 !important;
            padding-bottom: 12px !important;
            margin-bottom: 16px !important;
        }
        .card {
            border: 1px solid #444 !important;
            box-shadow: none !important;
            page-break-inside: avoid;
            margin-bottom: 15px !important;
        }
        .table {
            border-color: #333 !important;
            font-size: 9.5pt !important;
        }
        .table th, .table td {
            border-color: #444 !important;
            padding: 4px 6px !important;
        }
        .table thead th {
            background-color: #f0f0f0 !important;
            color: #000 !important;
            font-weight: bold !important;
        }
        .badge {
            border: 1px solid #666 !important;
            color: #000 !important;
            background: transparent !important;
        }
        .print-signatures {
            margin-top: 50px !important;
            page-break-inside: avoid;
            display: block !important;
        }
        .signature-line {
            border-top: 1px dashed #333;
            width: 80%;
            margin: 0 auto 6px auto;
        }
    }
</style>
@endpush

@section('content')
<div class="container-fluid px-0">
    <!-- Top Action Bar (Screen Only) -->
    <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2 no-print">
        <div>
            <h4 class="mb-0 fw-bold text-dark"><i class="bi bi-cash-stack text-success me-2"></i>{{ __('Loan Report') }}</h4>
            <span class="text-muted small">{{ __('Detailed summary of loan disbursement, collections, balances, area breakdown and interest earned.') }}</span>
        </div>
        <div class="btn-group">
            <button type="button" onclick="window.print()" class="btn btn-primary btn-sm px-3 shadow-sm">
                <i class="bi bi-printer me-1"></i>{{ __('Print Report') }}
            </button>
            <a href="{{ route('reports.export', array_merge(request()->query(), ['report' => 'loans'])) }}" class="btn btn-outline-success btn-sm">
                <i class="bi bi-file-earmark-excel me-1"></i>{{ __('Export CSV') }}
            </a>
        </div>
    </div>

    <!-- Official Report Header (Visible on Screen and Print) -->
    <div class="report-header bg-white p-3 p-md-4 rounded shadow-sm mb-3 text-center border">
        <h3 class="fw-bold mb-1 text-uppercase text-dark tracking-wide">{{ $orgName }}</h3>
        @if ($orgAddress)
            <div class="text-secondary small mb-1"><i class="bi bi-geo-alt me-1 no-print"></i>{{ $orgAddress }}</div>
        @endif
        <div class="text-secondary small mb-2">
            @if ($orgPhone)
                <span><i class="bi bi-telephone me-1 no-print"></i>{{ __('Phone') }}: {{ $orgPhone }}</span>
            @endif
            @if ($orgPhone && $orgEmail) &nbsp;|&nbsp; @endif
            @if ($orgEmail)
                <span><i class="bi bi-envelope me-1 no-print"></i>{{ __('Email') }}: {{ $orgEmail }}</span>
            @endif
        </div>
        <div class="d-inline-block px-3 py-1 bg-light rounded-pill border mb-2">
            <h6 class="mb-0 fw-bold text-success">{{ __('Loan Financial Report') }} ({{ __('ঋণ প্রতিবেদন') }})</h6>
        </div>
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 text-muted small pt-2 border-top">
            <div>
                <strong>{{ __('Report Period') }}:</strong>
                @if ($dateFrom && $dateTo)
                    <span class="badge bg-success-subtle text-success border px-2 py-1 fs-7">
                        {{ \Carbon\Carbon::parse($dateFrom)->format('d M, Y') }} — {{ \Carbon\Carbon::parse($dateTo)->format('d M, Y') }}
                    </span>
                @elseif ($dateFrom)
                    <span class="badge bg-success-subtle text-success border px-2 py-1 fs-7">
                        {{ \Carbon\Carbon::parse($dateFrom)->format('d M, Y') }} — {{ __('Present') }}
                    </span>
                @elseif ($dateTo)
                    <span class="badge bg-success-subtle text-success border px-2 py-1 fs-7">
                        {{ __('Until') }} {{ \Carbon\Carbon::parse($dateTo)->format('d M, Y') }}
                    </span>
                @else
                    <span class="badge bg-secondary-subtle text-secondary border px-2 py-1 fs-7">{{ __('All Time') }}</span>
                @endif
            </div>
            <div>
                <strong>{{ __('Printing Date') }}:</strong> {{ now()->format('d-m-Y h:i A') }}
                &nbsp;|&nbsp;
                <strong>{{ __('Officer') }}:</strong> {{ auth()->user()->name }}
            </div>
        </div>
    </div>

    <!-- Filter Section (Screen Only) -->
    <div class="card shadow-sm mb-3 no-print border-0">
        <div class="card-body bg-light rounded p-3">
            <!-- Quick Date Presets -->
            <div class="d-flex align-items-center flex-wrap gap-2 mb-3">
                <span class="text-muted small fw-semibold me-1"><i class="bi bi-lightning-charge me-1"></i>{{ __('Quick Presets') }}:</span>
                <button type="button" class="btn btn-outline-secondary btn-sm date-preset-btn" onclick="applyPreset('today')">{{ __('Today') }}</button>
                <button type="button" class="btn btn-outline-secondary btn-sm date-preset-btn" onclick="applyPreset('yesterday')">{{ __('Yesterday') }}</button>
                <button type="button" class="btn btn-outline-secondary btn-sm date-preset-btn" onclick="applyPreset('this_week')">{{ __('This Week') }}</button>
                <button type="button" class="btn btn-outline-secondary btn-sm date-preset-btn" onclick="applyPreset('this_month')">{{ __('This Month') }}</button>
                <button type="button" class="btn btn-outline-secondary btn-sm date-preset-btn" onclick="applyPreset('this_year')">{{ __('This Year') }}</button>
                <button type="button" class="btn btn-outline-secondary btn-sm date-preset-btn" onclick="applyPreset('all_time')">{{ __('All Time') }}</button>
            </div>

            <form id="loanFilterForm" class="row g-2 align-items-end" method="GET" action="{{ route('reports.loans') }}">
                <input type="hidden" name="all_time" id="all_time_input" value="{{ request('all_time') ? '1' : '' }}">
                
                <div class="col-md-2 col-sm-6">
                    <label class="form-label small fw-semibold text-muted mb-1">{{ __('Date From') }}</label>
                    <input type="date" name="date_from" id="filter_date_from" class="form-control form-control-sm" value="{{ $dateFrom }}">
                </div>
                <div class="col-md-2 col-sm-6">
                    <label class="form-label small fw-semibold text-muted mb-1">{{ __('Date To') }}</label>
                    <input type="date" name="date_to" id="filter_date_to" class="form-control form-control-sm" value="{{ $dateTo }}">
                </div>
                <div class="col-md-2 col-sm-6">
                    <label class="form-label small fw-semibold text-muted mb-1">{{ __('Area') }}</label>
                    <select name="area_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Areas') }}</option>
                        @foreach ($areas as $area)
                            <option value="{{ $area->id }}" @selected(request('area_id') == $area->id)>{{ $area->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-2 col-sm-6">
                    <label class="form-label small fw-semibold text-muted mb-1">{{ __('Loan Product') }}</label>
                    <select name="product_id" class="form-select form-select-sm">
                        <option value="">{{ __('All Products') }}</option>
                        @foreach ($products as $prod)
                            <option value="{{ $prod->id }}" @selected(request('product_id') == $prod->id)>{{ $prod->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-2 col-sm-6">
                    <label class="form-label small fw-semibold text-muted mb-1">{{ __('Status') }}</label>
                    <select name="status" class="form-select form-select-sm">
                        <option value="">{{ __('All Status') }}</option>
                        @foreach (['disbursed', 'active', 'paid', 'overdue', 'closed'] as $st)
                            <option value="{{ $st }}" @selected(request('status') === $st)>{{ __(ucfirst($st)) }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-2 col-sm-6 d-flex gap-2">
                    <button type="submit" class="btn btn-primary btn-sm flex-grow-1 shadow-sm">
                        <i class="bi bi-funnel me-1"></i>{{ __('Filter') }}
                    </button>
                    <a href="{{ route('reports.loans') }}" class="btn btn-outline-secondary btn-sm" title="{{ __('Reset Filter') }}">
                        <i class="bi bi-arrow-counterclockwise"></i>
                    </a>
                </div>
            </form>
        </div>
    </div>

    <!-- KPI Summary Cards -->
    <div class="row g-3 mb-4">
        <!-- Total Loan Provide -->
        <div class="col-6 col-md-3">
            <div class="card shadow-sm border-0 report-card h-100 bg-white">
                <div class="card-body p-3">
                    <div class="d-flex align-items-center justify-content-between mb-2">
                        <span class="text-muted small fw-semibold">{{ __('Total Loan Provide') }}</span>
                        <div class="rounded-circle bg-success-subtle text-success p-2 lh-1 no-print">
                            <i class="bi bi-arrow-up-right fs-6"></i>
                        </div>
                    </div>
                    <div class="fs-4 fw-bold text-success">৳{{ number_format($summary['total_loan_provide'], 2) }}</div>
                    <div class="text-muted small mt-1">
                        <span class="badge bg-success-subtle text-success border-0 px-2">{{ $summary['loans_provided_count'] }} {{ __('Loans Disbursed') }}</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Loan Collection -->
        <div class="col-6 col-md-3">
            <div class="card shadow-sm border-0 report-card h-100 bg-white">
                <div class="card-body p-3">
                    <div class="d-flex align-items-center justify-content-between mb-2">
                        <span class="text-muted small fw-semibold">{{ __('Loan Collection') }}</span>
                        <div class="rounded-circle bg-primary-subtle text-primary p-2 lh-1 no-print">
                            <i class="bi bi-cash-coin fs-6"></i>
                        </div>
                    </div>
                    <div class="fs-4 fw-bold text-primary">৳{{ number_format($summary['loan_collection'], 2) }}</div>
                    <div class="text-muted small mt-1">
                        <span class="badge bg-primary-subtle text-primary border-0 px-2">{{ $summary['collection_count'] }} {{ __('Collections') }}</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Interest Earned -->
        <div class="col-6 col-md-3">
            <div class="card shadow-sm border-0 report-card h-100 bg-white">
                <div class="card-body p-3">
                    <div class="d-flex align-items-center justify-content-between mb-2">
                        <span class="text-muted small fw-semibold">{{ __('Interest Earned') }}</span>
                        <div class="rounded-circle bg-info-subtle text-info p-2 lh-1 no-print">
                            <i class="bi bi-graph-up-arrow fs-6"></i>
                        </div>
                    </div>
                    <div class="fs-4 fw-bold text-info">৳{{ number_format($summary['interest_earned'], 2) }}</div>
                    <div class="text-muted small mt-1">
                        <span class="badge bg-info-subtle text-info border-0 px-2">{{ __('Earned in Period') }}</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Loan Balance (Outstanding) -->
        <div class="col-6 col-md-3">
            <div class="card shadow-sm border-0 report-card h-100 bg-white">
                <div class="card-body p-3">
                    <div class="d-flex align-items-center justify-content-between mb-2">
                        <span class="text-muted small fw-semibold">{{ __('Loan Balance') }}</span>
                        <div class="rounded-circle bg-warning-subtle text-warning p-2 lh-1 no-print">
                            <i class="bi bi-clock-history fs-6"></i>
                        </div>
                    </div>
                    <div class="fs-4 fw-bold text-warning">৳{{ number_format($summary['loan_balance'], 2) }}</div>
                    <div class="text-muted small mt-1">
                        <span class="badge bg-warning-subtle text-warning border-0 px-2">{{ $summary['active_loans_count'] }} {{ __('Active Loans') }}</span>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Area Wise Loan Balance Table -->
    <div class="card shadow-sm border mb-4">
        <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
            <h6 class="mb-0 fw-bold text-dark">
                <i class="bi bi-geo-alt-fill text-danger me-2"></i>{{ __('Area Wise Loan Balance') }} ({{ __('এরিয়াভিত্তিক ঋণ স্থিতি') }})
            </h6>
            <span class="badge bg-light text-dark border">{{ count($areaWise) }} {{ __('Areas') }}</span>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover table-striped table-bordered align-middle mb-0">
                    <thead class="table-light">
                        <tr class="text-secondary small">
                            <th style="width: 50px;" class="text-center">#</th>
                            <th>{{ __('Area') }}</th>
                            <th class="text-center" style="width: 120px;">{{ __('Active Loans') }}</th>
                            <th class="text-end" style="width: 150px;">{{ __('Total Loan Provide') }}</th>
                            <th class="text-end" style="width: 150px;">{{ __('Loan Collection') }}</th>
                            <th class="text-end" style="width: 150px;">{{ __('Interest Earned') }}</th>
                            <th class="text-end" style="width: 170px;">{{ __('Loan Balance') }}</th>
                            <th class="text-end" style="width: 130px;">{{ __('Overdue') }}</th>
                            <th class="text-center" style="width: 90px;">{{ __('Share') }} (%)</th>
                        </tr>
                    </thead>
                    <tbody>
                        @php
                            $sumAreaLoans = 0;
                            $sumAreaProvided = 0;
                            $sumAreaCollection = 0;
                            $sumAreaInterest = 0;
                            $sumAreaBalance = 0;
                            $sumAreaOverdue = 0;
                        @endphp
                        @forelse ($areaWise as $index => $row)
                            @php
                                $sumAreaLoans += $row->active_loans;
                                $sumAreaProvided += $row->loan_provided;
                                $sumAreaCollection += $row->loan_collection;
                                $sumAreaInterest += $row->interest_earned;
                                $sumAreaBalance += $row->loan_balance;
                                $sumAreaOverdue += $row->overdue;
                            @endphp
                            <tr>
                                <td class="text-center text-muted small">{{ $index + 1 }}</td>
                                <td class="fw-semibold text-dark">
                                    {{ $row->area_name }}
                                    @if ($row->area_code)
                                        <span class="badge bg-light text-secondary border ms-1 small">{{ $row->area_code }}</span>
                                    @endif
                                </td>
                                <td class="text-center">
                                    <span class="badge bg-light text-dark border px-2 py-1">{{ $row->active_loans }}</span>
                                </td>
                                <td class="text-end text-success fw-medium">৳{{ number_format($row->loan_provided, 2) }}</td>
                                <td class="text-end text-primary fw-medium">৳{{ number_format($row->loan_collection, 2) }}</td>
                                <td class="text-end text-info fw-medium">৳{{ number_format($row->interest_earned, 2) }}</td>
                                <td class="text-end fw-bold text-dark">৳{{ number_format($row->loan_balance, 2) }}</td>
                                <td class="text-end {{ $row->overdue > 0 ? 'text-danger fw-bold' : 'text-muted' }}">৳{{ number_format($row->overdue, 2) }}</td>
                                <td class="text-center">
                                    <span class="small fw-semibold">{{ $row->percentage }}%</span>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="9" class="text-center text-muted py-4">{{ __('No area data available.') }}</td>
                            </tr>
                        @endforelse
                    </tbody>
                    @if (count($areaWise) > 0)
                        <tfoot class="table-light fw-bold">
                            <tr>
                                <td colspan="2" class="text-uppercase text-center">{{ __('Grand Total') }} ({{ __('সর্বমোট') }})</td>
                                <td class="text-center"><span class="badge bg-dark text-white">{{ $sumAreaLoans }}</span></td>
                                <td class="text-end text-success">৳{{ number_format($sumAreaProvided, 2) }}</td>
                                <td class="text-end text-primary">৳{{ number_format($sumAreaCollection, 2) }}</td>
                                <td class="text-end text-info">৳{{ number_format($sumAreaInterest, 2) }}</td>
                                <td class="text-end text-dark fs-6">৳{{ number_format($sumAreaBalance, 2) }}</td>
                                <td class="text-end text-danger">৳{{ number_format($sumAreaOverdue, 2) }}</td>
                                <td class="text-center">100%</td>
                            </tr>
                        </tfoot>
                    @endif
                </table>
            </div>
        </div>
    </div>



    <!-- Official Print Signatures (Shown on Print) -->
    <div class="print-signatures print-only">
        <div class="row text-center mt-5 pt-4">
            <div class="col-3">
                <div class="signature-line"></div>
                <div class="fw-bold small">{{ __('Prepared By') }}</div>
                <div class="text-muted" style="font-size: 8pt;">({{ __('প্রস্তুতকারী') }})</div>
            </div>
            <div class="col-3">
                <div class="signature-line"></div>
                <div class="fw-bold small">{{ __('Field Supervisor') }}</div>
                <div class="text-muted" style="font-size: 8pt;">({{ __('ফিল্ড সুপারভাইজার') }})</div>
            </div>
            <div class="col-3">
                <div class="signature-line"></div>
                <div class="fw-bold small">{{ __('Accountant') }}</div>
                <div class="text-muted" style="font-size: 8pt;">({{ __('হিসাবরক্ষক') }})</div>
            </div>
            <div class="col-3">
                <div class="signature-line"></div>
                <div class="fw-bold small">{{ __('Branch Manager') }}</div>
                <div class="text-muted" style="font-size: 8pt;">({{ __('শাখা ব্যবস্থাপক') }})</div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
    function applyPreset(preset) {
        const form = document.getElementById('loanFilterForm');
        const fromInput = document.getElementById('filter_date_from');
        const toInput = document.getElementById('filter_date_to');
        const allTimeInput = document.getElementById('all_time_input');

        const now = new Date();
        const formatDate = (d) => {
            const year = d.getFullYear();
            const month = String(d.getMonth() + 1).padStart(2, '0');
            const day = String(d.getDate()).padStart(2, '0');
            return `${year}-${month}-${day}`;
        };

        allTimeInput.value = '';

        if (preset === 'today') {
            const todayStr = formatDate(now);
            fromInput.value = todayStr;
            toInput.value = todayStr;
        } else if (preset === 'yesterday') {
            const y = new Date(now);
            y.setDate(y.getDate() - 1);
            const yStr = formatDate(y);
            fromInput.value = yStr;
            toInput.value = yStr;
        } else if (preset === 'this_week') {
            const day = now.getDay();
            const diff = now.getDate() - day + (day === 0 ? -6 : 1); // Monday
            const start = new Date(now.setDate(diff));
            fromInput.value = formatDate(start);
            toInput.value = formatDate(new Date());
        } else if (preset === 'this_month') {
            const start = new Date(now.getFullYear(), now.getMonth(), 1);
            fromInput.value = formatDate(start);
            toInput.value = formatDate(new Date());
        } else if (preset === 'this_year') {
            const start = new Date(now.getFullYear(), 0, 1);
            fromInput.value = formatDate(start);
            toInput.value = formatDate(new Date());
        } else if (preset === 'all_time') {
            fromInput.value = '';
            toInput.value = '';
            allTimeInput.value = '1';
        }

        form.submit();
    }
</script>
@endpush