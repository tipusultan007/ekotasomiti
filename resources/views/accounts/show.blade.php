@extends('layouts.app')

@section('title', __('Account :no', ['no' => $account->display_no]))

@section('content')
@php
    $activeLoanStatuses = \App\Models\Account::ACTIVE_LOAN_STATUSES;
    $savingsTotal = $account->savingsAccounts->where('status', 'active')->sum('current_balance');
    $loanOutstanding = $account->loans->whereIn('status', $activeLoanStatuses)->sum('outstanding');
@endphp

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h4 class="mb-1 fw-bold">
            {{ __('A/C') }} <span class="font-monospace">{{ $account->display_no }}</span>
            <span class="badge {{ $account->status === 'active' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary' }} rounded-pill fs-6 align-middle ms-1">{{ __(ucfirst($account->status)) }}</span>
        </h4>
        <div class="text-muted">
            <a href="{{ route('members.show', $account->member) }}" class="fw-semibold text-decoration-none">{{ $account->member->name }}</a>
            · {{ $account->area?->name ?? __('No area') }}
            · {{ __('Opened') }} {{ $account->opened_at?->format('d M Y') }}
            @if ($account->closed_at) · {{ __('Closed') }} {{ $account->closed_at->format('d M Y') }} @endif
        </div>
    </div>
    <div class="d-flex flex-wrap gap-2">
        <a href="{{ route('members.statement', ['member' => $account->member, 'account' => $account->id]) }}" class="btn btn-outline-info btn-sm"><i class="bi bi-journal-text me-1"></i>{{ __('Account Statement') }}</a>
        @if ($account->status === 'active')
            <a href="{{ route('savings.accounts.create', ['member_id' => $account->member_id]) }}" class="btn btn-outline-primary btn-sm"><i class="bi bi-plus-lg me-1"></i>{{ __('Add Savings') }}</a>
            <a href="{{ route('loans.applications.create', ['member_id' => $account->member_id]) }}" class="btn btn-outline-primary btn-sm"><i class="bi bi-plus-lg me-1"></i>{{ __('Add Loan') }}</a>
        @endif
        @if ($canClose)
            <form method="POST" action="{{ route('accounts.close', $account) }}" class="d-inline" data-confirm="{{ __('Close account :no? Its number will not be given to anyone else.', ['no' => $account->display_no]) }}">
                @csrf
                @idempotencyKey
                <button class="btn btn-outline-danger btn-sm"><i class="bi bi-lock me-1"></i>{{ __('Close Account') }}</button>
            </form>
        @endif
    </div>
</div>

@error('account') <div class="alert alert-danger">{{ $message }}</div> @enderror

<div class="row g-3 mb-4">
    <div class="col-sm-6">
        <div class="card shadow-sm border-0 h-100"><div class="card-body">
            <div class="text-muted small">{{ __('Savings Balance') }}</div>
            <div class="fs-4 fw-bold text-success">৳{{ number_format($savingsTotal, 2) }}</div>
        </div></div>
    </div>
    <div class="col-sm-6">
        <div class="card shadow-sm border-0 h-100"><div class="card-body">
            <div class="text-muted small">{{ __('Loan Outstanding') }}</div>
            <div class="fs-4 fw-bold text-danger">৳{{ number_format($loanOutstanding, 2) }}</div>
        </div></div>
    </div>
</div>

<div class="card shadow-sm border-0 mb-4">
    <div class="card-header bg-white fw-semibold"><i class="bi bi-wallet2 text-success me-1"></i>{{ __('Savings Accounts') }}</div>
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light small"><tr><th>{{ __('Program') }}</th><th>{{ __('Opening Date') }}</th><th class="text-end">{{ __('Balance') }}</th><th class="text-center">{{ __('Status') }}</th></tr></thead>
            <tbody>
                @forelse ($account->savingsAccounts as $savings)
                    <tr>
                        <td><a href="{{ route('savings.accounts.transactions', $savings) }}" class="fw-semibold text-decoration-none">{{ __($savings->program?->name ?? '—') }}</a></td>
                        <td>{{ $savings->opening_date?->format('d M Y') }}</td>
                        <td class="text-end">৳{{ number_format($savings->current_balance, 2) }}</td>
                        <td class="text-center"><span class="badge {{ $savings->status === 'active' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary' }}">{{ __(ucfirst($savings->status)) }}</span></td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="text-center text-muted py-3">{{ __('No savings in this account.') }}</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>

<div class="card shadow-sm border-0">
    <div class="card-header bg-white fw-semibold"><i class="bi bi-cash-coin text-primary me-1"></i>{{ __('Loans') }}</div>
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light small"><tr><th>{{ __('Product') }}</th><th>{{ __('Disbursement') }}</th><th class="text-end">{{ __('Principal') }}</th><th class="text-end">{{ __('Outstanding') }}</th><th class="text-center">{{ __('Status') }}</th></tr></thead>
            <tbody>
                @forelse ($account->loans as $loan)
                    <tr>
                        <td><a href="{{ route('loans.show', $loan) }}" class="fw-semibold text-decoration-none">{{ __($loan->product?->name ?? '—') }}</a></td>
                        <td>{{ $loan->disbursement_date?->format('d M Y') }}</td>
                        <td class="text-end">৳{{ number_format($loan->principal_amount, 2) }}</td>
                        <td class="text-end">৳{{ number_format($loan->outstanding, 2) }}</td>
                        <td class="text-center"><span class="badge {{ in_array($loan->status, $activeLoanStatuses) ? 'bg-primary-subtle text-primary' : 'bg-secondary-subtle text-secondary' }}">{{ __(ucfirst(str_replace('_', ' ', $loan->status))) }}</span></td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="text-center text-muted py-3">{{ __('No loans in this account.') }}</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
