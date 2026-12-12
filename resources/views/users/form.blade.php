@extends('layouts.app')

@section('title', $user->exists ? __('Edit User') : __('Add New User'))

@section('content')
<div class="row justify-content-center">
    <div class="col-lg-8">
        <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px;">
            <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                <h5 class="mb-0 fw-bold text-dark">
                    <i class="bi {{ $user->exists ? 'bi-person-gear' : 'bi-person-plus-fill' }} text-primary me-2"></i>
                    {{ $user->exists ? __('Edit User / Officer') : __('Add New User / Officer') }}
                </h5>
                <a href="{{ route('users.index') }}" class="btn btn-sm btn-outline-secondary">
                    <i class="bi bi-arrow-left me-1"></i>{{ __('Back to List') }}
                </a>
            </div>
            <div class="card-body p-4">
                <form method="POST" action="{{ $user->exists ? route('users.update', $user) : route('users.store') }}">
                    @csrf
                    @if ($user->exists) @method('PUT') @endif

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('Full Name') }} <span class="text-danger">*</span></label>
                            <input type="text" name="name" class="form-control @error('name') is-invalid @enderror" value="{{ old('name', $user->name) }}" placeholder="{{ __('e.g. Md. Jahangir Alam') }}" required>
                            @error('name') <div class="invalid-feedback">{{ $message }}</div> @enderror
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('Phone Number') }}</label>
                            <input type="text" name="phone" class="form-control @error('phone') is-invalid @enderror" value="{{ old('phone', $user->phone) }}" placeholder="{{ __('e.g. 01712345678') }}">
                            @error('phone') <div class="invalid-feedback">{{ $message }}</div> @enderror
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('Email (Login ID)') }} <span class="text-danger">*</span></label>
                            <input type="email" name="email" class="form-control @error('email') is-invalid @enderror" value="{{ old('email', $user->email) }}" placeholder="{{ __('user@ekota.com') }}" required>
                            @error('email') <div class="invalid-feedback">{{ $message }}</div> @enderror
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">
                                {{ __('Password') }} {!! $user->exists ? '<span class="text-muted fw-normal">(' . __('leave blank to keep current') . ')</span>' : '<span class="text-danger">*</span>' !!}
                            </label>
                            <input type="password" name="password" class="form-control @error('password') is-invalid @enderror" placeholder="{{ $user->exists ? __('••••••••') : __('Minimum 6 characters') }}" {{ $user->exists ? '' : 'required' }}>
                            @error('password') <div class="invalid-feedback">{{ $message }}</div> @enderror
                        </div>

                        <div class="col-md-12">
                            <label class="form-label fw-semibold small text-dark">{{ __('Roles & Permissions') }}</label>
                            <select name="roles[]" class="form-select select2 @error('roles') is-invalid @enderror" multiple data-placeholder="{{ __('Select user roles...') }}">
                                @foreach ($roles as $role)
                                    <option value="{{ $role->name }}" @selected(in_array($role->name, old('roles', $user->roles->pluck('name')->toArray())))>
                                        {{ ucwords(str_replace('_', ' ', $role->name)) }}
                                    </option>
                                @endforeach
                            </select>
                            <div class="form-text small text-muted">{{ __('Select "Field Officer" if this user collects deposits/repayments in the field.') }}</div>
                            @error('roles') <div class="invalid-feedback">{{ $message }}</div> @enderror
                        </div>

                        <div class="col-md-12">
                            <label class="form-label fw-semibold small text-dark">{{ __('Assigned Working Areas') }}</label>
                            <select name="areas[]" class="form-select select2 @error('areas') is-invalid @enderror" multiple data-placeholder="{{ __('Select areas assigned to this user/officer...') }}">
                                @foreach ($areas as $area)
                                    <option value="{{ $area->id }}" @selected(in_array($area->id, old('areas', $user->areas->pluck('id')->toArray())))>
                                        {{ $area->name }} ({{ $area->code }})
                                    </option>
                                @endforeach
                            </select>
                            <div class="form-text small text-muted">{{ __('Field officers will see member accounts in their assigned areas.') }}</div>
                            @error('areas') <div class="invalid-feedback">{{ $message }}</div> @enderror
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold small text-dark">{{ __('Account Status') }}</label>
                            <select name="is_active" class="form-select">
                                <option value="1" @selected(old('is_active', $user->exists ? $user->is_active : true) == true)>{{ __('Active') }}</option>
                                <option value="0" @selected(old('is_active', $user->exists ? $user->is_active : true) == false)>{{ __('Inactive') }}</option>
                            </select>
                        </div>
                    </div>

                    <div class="d-flex justify-content-end gap-2 mt-4 pt-3 border-top">
                        <a href="{{ route('users.index') }}" class="btn btn-outline-secondary px-4">{{ __('Cancel') }}</a>
                        <button type="submit" class="btn btn-primary px-4">
                            <i class="bi bi-check-lg me-1"></i>{{ $user->exists ? __('Update User') : __('Create User') }}
                        </button>
                    </div>
                </form>
            </div>
        </div>

        @if ($user->exists)
            @php $sessionMinutes = config('sanctum.expiration'); @endphp
            <div class="card shadow-sm border-0 mb-4" style="border-radius: 14px;">
                <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="mb-0 fw-bold text-dark">
                            <i class="bi bi-phone text-primary me-2"></i>{{ __('Mobile App Devices') }}
                        </h6>
                        <div class="small text-muted">
                            {{ __('Phones currently signed in to the field app.') }}
                            @if ($sessionMinutes)
                                {{ __('Sessions expire after :days days.', ['days' => round($sessionMinutes / 1440)]) }}
                            @endif
                        </div>
                    </div>
                    @if ($user->tokens->isNotEmpty())
                        <form method="POST" action="{{ route('users.tokens.destroy-all', $user) }}" data-confirm="{{ __('Sign out all mobile devices for this user?') }}">
                            @csrf @method('DELETE')
                            <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3">
                                <i class="bi bi-box-arrow-right me-1"></i>{{ __('Sign out all') }}
                            </button>
                        </form>
                    @endif
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr class="small text-secondary">
                                    <th class="ps-4">{{ __('Device') }}</th>
                                    <th>{{ __('Signed In') }}</th>
                                    <th>{{ __('Last Used') }}</th>
                                    <th>{{ __('Expires') }}</th>
                                    <th class="text-end pe-4">{{ __('Action') }}</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse ($user->tokens as $token)
                                    <tr>
                                        <td class="ps-4 fw-semibold font-monospace small">{{ $token->name }}</td>
                                        <td class="small">{{ $token->created_at?->format('d-m-Y h:i A') }}</td>
                                        <td class="small">{{ $token->last_used_at?->diffForHumans() ?? '—' }}</td>
                                        <td class="small">
                                            @php
                                                $expiresAt = $token->expires_at
                                                    ?? ($sessionMinutes ? $token->created_at?->copy()->addMinutes($sessionMinutes) : null);
                                            @endphp
                                            @if ($expiresAt)
                                                <span class="{{ $expiresAt->isPast() ? 'text-danger' : '' }}">{{ $expiresAt->format('d-m-Y') }}</span>
                                            @else
                                                <span class="text-muted">{{ __('Never') }}</span>
                                            @endif
                                        </td>
                                        <td class="text-end pe-4">
                                            <form method="POST" action="{{ route('users.tokens.destroy', [$user, $token->id]) }}" class="d-inline" data-confirm="{{ __('Sign out this device?') }}">
                                                @csrf @method('DELETE')
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2 py-1">
                                                    <i class="bi bi-x-circle me-1"></i>{{ __('Revoke') }}
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="5" class="text-center text-muted py-4 small">{{ __('No devices are signed in.') }}</td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        @endif
    </div>
</div>
@endsection
