@extends('layouts.app')

@section('title', __('Edit Loan - :no', ['no' => $loan->loan_no]))

@section('content')
<div class="card shadow-sm" style="max-width: 800px;">
    <div class="card-header bg-white d-flex justify-content-between align-items-center">
        <span class="fw-semibold">{{ __('Edit Loan — :no', ['no' => $loan->loan_no]) }}</span>
        <span class="badge {{ match($loan->status) { 'completed' => 'bg-success', 'overdue' => 'bg-danger', 'active' => 'bg-info', 'written_off' => 'bg-dark', default => 'bg-secondary' } }}">
            {{ __(ucfirst($loan->status)) }}
        </span>
    </div>
    <div class="card-body">
        <div class="alert alert-light border mb-4">
            <div class="row g-2">
                <div class="col-sm-6">
                    <span class="text-muted">{{ __('Member') }}:</span> <strong>{{ $loan->member->name }}</strong> ({{ $loan->member->account_no ?? $loan->member->member_no ?? 'ID: '.$loan->member_id }})
                </div>
                <div class="col-sm-6">
                    <span class="text-muted">{{ __('Product') }}:</span> <strong>{{ $loan->product->name }}</strong> ({{ ucfirst($loan->frequency) }})
                </div>
                <div class="col-sm-6">
                    <span class="text-muted">{{ __('Total Paid') }}:</span> <strong class="text-success">৳{{ number_format($loan->total_paid, 2) }}</strong>
                </div>
                <div class="col-sm-6">
                    <span class="text-muted">{{ __('Outstanding') }}:</span> <strong class="text-danger">৳{{ number_format($loan->outstanding, 2) }}</strong>
                </div>
            </div>
            @if ($hasRepayments)
                <div class="mt-2 text-warning small">
                    <i class="bi bi-info-circle me-1"></i>{{ __('Repayments have already been collected for this loan. Principal, interest, and term cannot be altered without deleting or reversing repayments first.') }}
                </div>
            @endif
        </div>

        <form method="POST" action="{{ route('loans.update', $loan) }}">
            @csrf
            @method('PUT')

            <div class="row g-3" id="loan-edit-form"
                 data-type="{{ $loan->interest_type ?? 'flat' }}"
                 data-frequency="{{ $loan->frequency ?? 'monthly' }}">
                <div class="col-12">
                    <label class="form-label">{{ __('Area') }}</label>
                    <select name="area_id" class="form-select select2">
                        <option value="">{{ __('Select Area') }}</option>
                        @foreach ($areas as $area)
                            <option value="{{ $area->id }}" @selected(old('area_id', $loan->area_id) == $area->id)>{{ $area->name }} ({{ $area->code }})</option>
                        @endforeach
                    </select>
                </div>

                <div class="col-12">
                    <label class="form-label fw-semibold">{{ __('Interest Type') }}</label>
                    @php $editMode = old('interest_mode', $loan->interest_mode ?? 'percentage'); @endphp
                    <div class="btn-group w-100" role="group" aria-label="{{ __('Interest type') }}">
                        <input type="radio" class="btn-check" name="interest_mode" id="edit_mode_pct" value="percentage" @checked($editMode === 'percentage') @disabled($hasRepayments) autocomplete="off">
                        <label class="btn btn-outline-primary" for="edit_mode_pct"><i class="bi bi-percent me-1"></i>{{ __('Percentage (%)') }}</label>
                        <input type="radio" class="btn-check" name="interest_mode" id="edit_mode_fixed" value="fixed" @checked($editMode === 'fixed') @disabled($hasRepayments) autocomplete="off">
                        <label class="btn btn-outline-primary" for="edit_mode_fixed"><i class="bi bi-cash me-1"></i>{{ __('Fixed (৳)') }}</label>
                    </div>
                    @if($hasRepayments)<input type="hidden" name="interest_mode" value="{{ $editMode }}">@endif
                </div>

                <div class="col-md-4">
                    <label class="form-label">{{ __('Principal Amount') }} <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <span class="input-group-text">৳</span>
                        <input type="number" step="0.01" min="1" name="principal_amount" id="edit_principal" class="form-control @error('principal_amount') is-invalid @enderror"
                               value="{{ old('principal_amount', $loan->principal_amount) }}"
                               @if($hasRepayments) readonly @else required @endif>
                    </div>
                    @error('principal_amount') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>

                <div class="col-md-4" id="edit-rate-wrap">
                    <label class="form-label">{{ __('Interest Rate') }} <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <input type="number" step="0.01" min="0" max="100" name="interest_rate" id="edit_rate" class="form-control @error('interest_rate') is-invalid @enderror"
                               value="{{ old('interest_rate', $loan->interest_rate) }}"
                               @if($hasRepayments) readonly @endif>
                        <span class="input-group-text">%</span>
                    </div>
                    @error('interest_rate') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>

                <div class="col-md-4" id="edit-fixed-wrap" style="display: none;">
                    <label class="form-label">{{ __('Fixed Interest') }} <span class="text-danger">*</span></label>
                    <div class="input-group">
                        <span class="input-group-text">৳</span>
                        <input type="number" step="0.01" min="0" name="fixed_interest_amount" id="edit_fixed" class="form-control @error('fixed_interest_amount') is-invalid @enderror"
                               value="{{ old('fixed_interest_amount', $loan->fixed_interest_amount) }}"
                               @if($hasRepayments) readonly @endif>
                    </div>
                    @error('fixed_interest_amount') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>

                <div class="col-md-4">
                    <label class="form-label">{{ __('Term (Installments)') }} <span class="text-danger">*</span></label>
                    <input type="number" min="1" name="term" id="edit_term" class="form-control @error('term') is-invalid @enderror"
                           value="{{ old('term', $loan->term) }}"
                           @if($hasRepayments) readonly @else required @endif>
                    @error('term') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>

                <div class="col-md-4">
                    <label class="form-label text-primary fw-semibold">{{ __('Per Installment') }}</label>
                    <div class="input-group">
                        <span class="input-group-text bg-primary-subtle text-primary">৳</span>
                        <input type="number" step="0.01" min="0.01" name="installment_amount" id="edit_installment" class="form-control fw-bold text-primary @error('installment_amount') is-invalid @enderror"
                               value="{{ old('installment_amount', $loan->installment_amount) }}"
                               @if($hasRepayments) readonly @endif>
                    </div>
                    @error('installment_amount') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>

                {{-- Live Total with Interest --}}
                <div id="edit-calc-summary" class="col-12" style="display: none;">
                    <div class="card border-0 shadow-sm" style="background: linear-gradient(135deg, #f0f7ff 0%, #e6f0fa 100%); border-radius: 12px; border: 1px solid #bfdbfe !important;">
                        <div class="card-body p-3">
                            <div class="d-flex justify-content-between align-items-center mb-2 flex-wrap gap-2">
                                <div class="d-flex align-items-center gap-2">
                                    <span class="badge bg-primary text-white px-2 py-1"><i class="bi bi-calculator me-1"></i>{{ __('Total with Interest') }}</span>
                                    <span class="text-secondary small fw-medium" id="edit-calc-label"></span>
                                </div>
                            </div>
                            <div class="row g-2 text-center">
                                <div class="col-6 col-md-3">
                                    <div class="bg-white p-2 rounded-3 border">
                                        <div class="text-muted small">{{ __('Principal') }}</div>
                                        <div class="fw-bold fs-6 text-dark" id="edit-calc-principal">৳0.00</div>
                                    </div>
                                </div>
                                <div class="col-6 col-md-3">
                                    <div class="bg-white p-2 rounded-3 border">
                                        <div class="text-muted small">{{ __('Total Interest') }}</div>
                                        <div class="fw-bold fs-6 text-warning-emphasis" id="edit-calc-interest">৳0.00</div>
                                    </div>
                                </div>
                                <div class="col-6 col-md-3">
                                    <div class="bg-white p-2 rounded-3 border border-success">
                                        <div class="text-success fw-bold small">{{ __('Total to be Paid') }}</div>
                                        <div class="fw-bold fs-5 text-success" id="edit-calc-total">৳0.00</div>
                                    </div>
                                </div>
                                <div class="col-6 col-md-3">
                                    <div class="bg-white p-2 rounded-3 border border-primary">
                                        <div class="text-primary fw-bold small">{{ __('Per Installment') }}</div>
                                        <div class="fw-bold fs-6 text-primary" id="edit-calc-install">৳0.00</div>
                                        <div class="text-muted" style="font-size: 11px;" id="edit-calc-note"></div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-md-4">
                    <label class="form-label">{{ __('Disbursement Date') }} <span class="text-danger">*</span></label>
                    <input type="date" name="disbursement_date" class="form-control @error('disbursement_date') is-invalid @enderror"
                           value="{{ old('disbursement_date', $loan->disbursement_date?->format('Y-m-d')) }}" required>
                    @error('disbursement_date') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>

                <div class="col-md-4">
                    <label class="form-label">{{ __('First Due Date') }}</label>
                    <input type="date" name="first_due_date" class="form-control @error('first_due_date') is-invalid @enderror"
                           value="{{ old('first_due_date', $loan->first_due_date?->format('Y-m-d')) }}">
                    @error('first_due_date') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>

                <div class="col-md-4">
                    <label class="form-label">{{ __('Status') }} <span class="text-danger">*</span></label>
                    <select name="status" class="form-select @error('status') is-invalid @enderror" required>
                        @foreach (['disbursed' => 'Disbursed', 'active' => 'Active', 'overdue' => 'Overdue', 'completed' => 'Completed', 'written_off' => 'Written Off', 'cancelled' => 'Cancelled'] as $val => $label)
                            <option value="{{ $val }}" @selected(old('status', $loan->status) === $val)>{{ __($label) }}</option>
                        @endforeach
                    </select>
                    @error('status') <div class="text-danger small mt-1">{{ $message }}</div> @enderror
                </div>
            </div>

            <div class="mt-4 pt-2 border-top d-flex gap-2">
                <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg me-1"></i>{{ __('Save Changes') }}</button>
                <a href="{{ route('loans.show', $loan) }}" class="btn btn-outline-secondary">{{ __('Cancel') }}</a>
            </div>
        </form>
    </div>
</div>
@endsection

@push('scripts')
<script>
    (function () {
        const form = document.getElementById('loan-edit-form');
        if (!form) return;
        const principalEl = document.getElementById('edit_principal');
        const rateEl = document.getElementById('edit_rate');
        const fixedEl = document.getElementById('edit_fixed');
        const termEl = document.getElementById('edit_term');
        const installEl = document.getElementById('edit_installment');
        const rateWrap = document.getElementById('edit-rate-wrap');
        const fixedWrap = document.getElementById('edit-fixed-wrap');
        const box = document.getElementById('edit-calc-summary');
        const type = form.dataset.type || 'flat';
        const frequency = form.dataset.frequency || 'monthly';
        const locked = {{ $hasRepayments ? 'true' : 'false' }};

        const getMode = () => (document.querySelector('input[name="interest_mode"]:checked')?.value || 'percentage');

        function syncModeUI() {
            const isFixed = getMode() === 'fixed';
            if (rateWrap) rateWrap.style.display = isFixed ? 'none' : '';
            if (fixedWrap) fixedWrap.style.display = isFixed ? '' : 'none';
        }

        const fmt = (n) => '৳' + (Number(n) || 0).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

        function calc() {
            const principal = parseFloat(principalEl?.value) || 0;
            const term = parseInt(termEl?.value, 10) || 0;
            const mode = getMode();
            const rate = parseFloat(rateEl?.value) || 0;
            const fixed = parseFloat(fixedEl?.value) || 0;
            let interest = 0, total = 0, per = 0;

            if (mode === 'fixed') {
                interest = Math.max(0, fixed);
                total = principal + interest;
                per = term > 0 ? total / term : 0;
            } else if (type === 'reducing') {
                let div = 12;
                if (frequency === 'daily') div = 365;
                else if (frequency === 'weekly') div = 52;
                const pr = (rate / div) / 100;
                if (pr > 0 && term > 0) {
                    const f = Math.pow(1 + pr, term);
                    per = principal * pr * f / (f - 1);
                    total = per * term;
                    interest = total - principal;
                } else {
                    interest = principal * (rate / 100);
                    total = principal + interest;
                    per = term > 0 ? total / term : 0;
                }
            } else {
                interest = principal * (rate / 100);
                total = principal + interest;
                per = term > 0 ? total / term : 0;
            }
            return { principal, term, mode, rate, fixed, interest, total, per };
        }

        function render(fromInstall = false) {
            const principal = parseFloat(principalEl?.value) || 0;
            if (principal <= 0) { if (box) box.style.display = 'none'; return; }
            let c = calc();
            let finalPer = c.per;

            if (installEl) {
                const manual = parseFloat(installEl.value) || 0;
                if (fromInstall && manual > 0 && c.term > 0) {
                    finalPer = manual;
                    c.total = manual * c.term;
                    c.interest = Math.max(0, c.total - principal);
                    if (c.mode === 'fixed') {
                        if (document.activeElement !== fixedEl && !locked) fixedEl.value = c.interest.toFixed(2);
                        c.fixed = c.interest;
                    } else {
                        const implied = principal > 0 ? (c.interest / principal * 100) : 0;
                        if (document.activeElement !== rateEl && !locked) rateEl.value = implied.toFixed(2);
                        c.rate = implied;
                    }
                } else if ((!installEl.dataset.manualEdited || !installEl.value) && !locked) {
                    if (c.per > 0) installEl.value = c.per.toFixed(2);
                    finalPer = c.per;
                } else if (manual > 0 && c.term > 0) {
                    finalPer = manual;
                    c.total = manual * c.term;
                    c.interest = Math.max(0, c.total - principal);
                }
            }

            document.getElementById('edit-calc-principal').textContent = fmt(principal);
            document.getElementById('edit-calc-interest').textContent = fmt(Math.max(0, c.interest));
            document.getElementById('edit-calc-total').textContent = fmt(Math.max(0, c.total));
            document.getElementById('edit-calc-label').textContent = c.mode === 'fixed'
                ? '৳' + (c.fixed || 0).toLocaleString('en-US', { minimumFractionDigits: 2 }) + ' fixed'
                : (c.rate || 0).toFixed(2) + '% • ' + (type === 'reducing' ? 'Reducing' : 'Flat');
            if (c.term > 0) {
                document.getElementById('edit-calc-install').textContent = fmt(finalPer);
                document.getElementById('edit-calc-note').textContent = c.term + ' installments';
            } else {
                document.getElementById('edit-calc-install').textContent = '-';
                document.getElementById('edit-calc-note').textContent = '';
            }
            box.style.display = 'block';
        }

        document.querySelectorAll('input[name="interest_mode"]').forEach(r => r.addEventListener('change', () => {
            syncModeUI();
            if (installEl) installEl.dataset.manualEdited = '';
            render(false);
        }));
        [principalEl, termEl, rateEl, fixedEl].forEach(el => {
            if (!el) return;
            el.addEventListener('input', () => { if (installEl && el !== installEl) installEl.dataset.manualEdited = ''; render(false); });
            el.addEventListener('change', () => render(false));
        });
        if (installEl) {
            installEl.addEventListener('input', function () { this.dataset.manualEdited = this.value ? 'true' : ''; render(true); });
            installEl.addEventListener('change', function () { this.dataset.manualEdited = this.value ? 'true' : ''; render(true); });
        }

        syncModeUI();
        render(false);
    })();
</script>
@endpush
