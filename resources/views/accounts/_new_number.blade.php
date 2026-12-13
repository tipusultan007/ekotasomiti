{{--
    Number field for a NEW member account: pre-filled with the next free number in the
    area, editable for paper-passbook numbers, and checked live against existing accounts.

    Params: $id (wrapper id), $class (wrapper classes), $hidden (start hidden).
    JS: window.ekotaAccountNumber(wrapper) returns { refresh(areaId), clear() }.
--}}
@php($wrapId = $id ?? 'new-account-no-wrap')
<div class="{{ $class ?? 'col-md-6' }}" id="{{ $wrapId }}" @if ($hidden ?? false) style="display: none;" @endif>
    <label class="form-label fw-semibold">{{ __('New account no') }}</label>
    <input type="number" min="1" step="1" name="new_account_no" data-role="number"
           class="form-control font-monospace @error('new_account_no') is-invalid @enderror"
           value="{{ old('new_account_no') }}">
    <input type="hidden" name="suggested_account_no" data-role="suggested" value="{{ old('suggested_account_no') }}">
    @error('new_account_no') <div class="invalid-feedback d-block">{{ $message }}</div> @enderror
    <div class="small mt-1" data-role="feedback"></div>
    <div class="form-text">{{ __('Filled with the next free number in the area. Change it only to keep a number from a paper passbook.') }}</div>
</div>

@pushOnce('scripts')
<script>
    window.ekotaAccountNumber = function (wrap) {
        const input = wrap.querySelector('[data-role="number"]');
        const suggested = wrap.querySelector('[data-role="suggested"]');
        const feedback = wrap.querySelector('[data-role="feedback"]');
        const checkUrl = @json(route('accounts.check-number'));
        const t = {
            next: @json(__('Next free number')),
            checking: @json(__('Checking...')),
            free: @json(__('Available')),
            taken: @json(__('Already used in this area')),
            acNo: @json(__('A/C')),
        };
        let areaId = null, timer = null, seq = 0;

        const pad = n => String(n).padStart({{ \App\Models\Account::numberLength() }}, '0');

        function show(state, text) {
            feedback.className = 'small mt-1 ' + (state === 'ok' ? 'text-success' : state === 'bad' ? 'text-danger fw-semibold' : 'text-muted');
            feedback.textContent = text || '';
            input.classList.toggle('is-invalid', state === 'bad');
            input.classList.toggle('is-valid', state === 'ok');
        }

        function query(params) {
            const url = new URL(checkUrl, window.location.origin);
            Object.entries(params).forEach(([k, v]) => { if (v !== null && v !== undefined && v !== '') url.searchParams.set(k, v); });
            return fetch(url, { headers: { Accept: 'application/json' } }).then(r => r.ok ? r.json() : Promise.reject(r));
        }

        function check() {
            const n = parseInt(input.value, 10);
            if (!n) { show('', ''); return; }
            if (n === parseInt(suggested.value, 10)) { show('ok', '✓ ' + t.acNo + ' ' + pad(n) + ' — ' + t.next); return; }
            const mine = ++seq;
            show('', t.checking);
            query({ area_id: areaId, no: n })
                .then(d => { if (mine === seq) show(d.available ? 'ok' : 'bad', (d.available ? '✓ ' + t.acNo + ' ' + pad(n) + ' — ' + t.free : '✗ ' + t.acNo + ' ' + pad(n) + ' — ' + t.taken)); })
                .catch(() => show('', ''));
        }

        input.addEventListener('input', () => { clearTimeout(timer); timer = setTimeout(check, 350); });

        return {
            // Load the next free number for the area; keeps a number the user typed by hand.
            refresh(newAreaId) {
                areaId = newAreaId || null;
                query({ area_id: areaId }).then(d => {
                    const next = parseInt(d.next_no, 10);
                    const typedByHand = input.value !== '' && suggested.value !== '' && parseInt(input.value, 10) !== parseInt(suggested.value, 10);
                    suggested.value = next;
                    if (!typedByHand) input.value = next;
                    check();
                }).catch(() => show('', ''));
            },
            clear() {
                input.value = '';
                suggested.value = '';
                show('', '');
            },
        };
    };
</script>
@endPushOnce
