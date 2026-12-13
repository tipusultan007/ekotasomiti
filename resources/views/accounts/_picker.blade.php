{{--
    Account (passbook) picker for savings / loan forms.
    Needs a select[name="member_id"] on the page; fills itself from members.accounts.
    $for = 'loan' | 'savings' (loan: defaults to an account without an active loan).
--}}
@php($pickerFor = $for ?? 'savings')
<div class="col-md-6">
    <label class="form-label fw-semibold">{{ __('Account No') }} <span class="text-danger">*</span></label>
    <select name="account_id" id="account-picker" class="form-select @error('account_id') is-invalid @enderror">
        <option value="">{{ __('Select a member first') }}</option>
    </select>
    @error('account_id') <div class="invalid-feedback d-block">{{ $message }}</div> @enderror
    <div class="form-text">{{ __('Savings and loans can share one account number. Choose an existing account or open a new one.') }}</div>
</div>
@include('accounts._new_number', ['id' => 'new-account-no-wrap', 'hidden' => true])

@push('scripts')
<script>
    (function () {
        const memberSelect = document.querySelector('select[name="member_id"]');
        const picker = document.getElementById('account-picker');
        const newWrap = document.getElementById('new-account-no-wrap');
        const areaSelect = document.querySelector('select[name="area_id"]');
        if (!memberSelect || !picker) return;

        const base = @json(url('members'));
        const forLoan = @json($pickerFor === 'loan');
        const t = {
            acNo: @json(__('A/C')),
            newAccount: @json(__('+ New account')),
            next: @json(__('next no')),
            hasLoan: @json(__('has an active loan')),
            selectMember: @json(__('Select a member first')),
        };
        let wanted = @json(old('account_id'));
        let memberAreaId = null;
        const numberField = window.ekotaAccountNumber(newWrap);

        // A new account opens in the area chosen on the form, else the member's area.
        const newAccountArea = () => (areaSelect && areaSelect.value) || memberAreaId;

        function toggle() {
            const isNew = picker.value === '' && !!memberSelect.value;
            newWrap.style.display = isNew ? '' : 'none';
            if (isNew) numberField.refresh(newAccountArea()); else numberField.clear();
            const opt = picker.selectedOptions[0];
            if (!isNew && areaSelect && opt && opt.dataset.area && window.jQuery) {
                jQuery(areaSelect).val(opt.dataset.area).trigger('change.select2');
            }
        }

        function load() {
            const memberId = memberSelect.value;
            picker.innerHTML = '';
            if (!memberId) {
                picker.add(new Option(t.selectMember, ''));
                toggle();
                return;
            }
            fetch(base + '/' + encodeURIComponent(memberId) + '/accounts', { headers: { Accept: 'application/json' } })
                .then(res => res.ok ? res.json() : Promise.reject(res))
                .then(data => {
                    memberAreaId = data.member_area_id;
                    picker.innerHTML = '';
                    let preferred = null;
                    data.accounts.forEach(a => {
                        let label = t.acNo + ' ' + a.account_no + (a.products ? ' – ' + a.products : '') + (a.area ? ' (' + a.area + ')' : '');
                        if (forLoan && a.has_active_loan) label += ' · ' + t.hasLoan;
                        const opt = new Option(label, a.id);
                        opt.dataset.area = a.area_id || '';
                        picker.add(opt);
                        if (!(forLoan && a.has_active_loan)) preferred = a.id;
                    });
                    picker.add(new Option(t.newAccount + ' (' + t.next + ': ' + data.next_no + ')', ''));
                    picker.value = wanted !== null ? String(wanted ?? '') : (preferred ?? '');
                    wanted = null;
                    toggle();
                })
                .catch(() => { picker.add(new Option(t.newAccount, '')); toggle(); });
        }

        if (window.jQuery) jQuery(memberSelect).on('change', load); else memberSelect.addEventListener('change', load);
        picker.addEventListener('change', toggle);
        if (areaSelect && window.jQuery) {
            jQuery(areaSelect).on('change', () => { if (picker.value === '' && memberSelect.value) numberField.refresh(newAccountArea()); });
        }
        load();
    })();
</script>
@endpush
