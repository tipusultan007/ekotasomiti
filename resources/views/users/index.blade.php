@extends('layouts.app')

@section('title', __('Users & Officers'))

@section('content')
<div class="d-flex flex-column flex-md-row justify-content-between align-items-start align-items-md-center mb-4 gap-2">
    <div>
        <h4 class="mb-1 fw-bold text-dark">
            <i class="bi bi-people-fill text-primary me-2"></i>{{ __('Users & Officers') }}
        </h4>
        <div class="text-muted small">
            {{ __('Manage all administrators, managers, and field officers in one place.') }}
        </div>
    </div>
    <a href="{{ route('users.create') }}" class="btn btn-primary btn-sm">
        <i class="bi bi-person-plus-fill me-1"></i>{{ __('Add New User') }}
    </a>
</div>

{{-- Role Tabs --}}
<div class="d-flex flex-wrap gap-2 mb-3">
    <a href="{{ route('users.index') }}" class="btn btn-sm {{ !request('role') ? 'btn-primary' : 'btn-outline-secondary' }} rounded-pill px-3">
        {{ __('All Users') }}
    </a>
    <a href="{{ route('users.index', ['role' => 'field_officer']) }}" class="btn btn-sm {{ request('role') === 'field_officer' ? 'btn-primary' : 'btn-outline-secondary' }} rounded-pill px-3">
        <i class="bi bi-person-badge me-1"></i>{{ __('Field Officers') }}
    </a>
    <a href="{{ route('users.index', ['role' => 'admin']) }}" class="btn btn-sm {{ request('role') === 'admin' ? 'btn-primary' : 'btn-outline-secondary' }} rounded-pill px-3">
        <i class="bi bi-shield-check me-1"></i>{{ __('Admins') }}
    </a>
    <a href="{{ route('users.index', ['role' => 'manager']) }}" class="btn btn-sm {{ request('role') === 'manager' ? 'btn-primary' : 'btn-outline-secondary' }} rounded-pill px-3">
        <i class="bi bi-briefcase me-1"></i>{{ __('Managers') }}
    </a>
</div>

{{-- Filters Form --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 12px;">
    <div class="card-body p-3">
        <form method="GET" action="{{ route('users.index') }}" class="row g-2 align-items-center">
            @if(request('role'))
                <input type="hidden" name="role" value="{{ request('role') }}">
            @endif
            <div class="col-md-4">
                <div class="input-group input-group-sm">
                    <span class="input-group-text bg-white border-end-0"><i class="bi bi-search text-muted"></i></span>
                    <input type="text" name="search" class="form-control border-start-0" placeholder="{{ __('Search by name, email, phone...') }}" value="{{ request('search') }}">
                </div>
            </div>
            <div class="col-md-3">
                <select name="area_id" class="form-select form-select-sm">
                    <option value="">{{ __('All Assigned Areas') }}</option>
                    @foreach ($areas as $area)
                        <option value="{{ $area->id }}" @selected(request('area_id') == $area->id)>{{ $area->name }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-3">
                <select name="status" class="form-select form-select-sm">
                    <option value="">{{ __('All Statuses') }}</option>
                    <option value="active" @selected(request('status') === 'active')>{{ __('Active') }}</option>
                    <option value="inactive" @selected(request('status') === 'inactive')>{{ __('Inactive') }}</option>
                </select>
            </div>
            <div class="col-md-2 d-flex gap-1">
                <button type="submit" class="btn btn-primary btn-sm flex-grow-1">{{ __('Filter') }}</button>
                @if (request()->hasAny(['search', 'area_id', 'status', 'role']))
                    <a href="{{ route('users.index') }}" class="btn btn-outline-secondary btn-sm" title="{{ __('Clear') }}">
                        <i class="bi bi-x-circle"></i>
                    </a>
                @endif
            </div>
        </form>
    </div>
</div>

{{-- Users List Card --}}
<div class="card shadow-sm border-0 mb-4" style="border-radius: 12px; overflow: hidden;">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                    <tr class="small text-secondary">
                        <th>{{ __('User') }}</th>
                        <th>{{ __('Phone') }}</th>
                        <th>{{ __('Roles') }}</th>
                        <th>{{ __('Assigned Areas') }}</th>
                        <th class="text-center">{{ __('Members') }}</th>
                        <th class="text-center">{{ __('Status') }}</th>
                        <th>{{ __('Last Login') }}</th>
                        <th class="text-end" style="width: 100px;">{{ __('Actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($users as $user)
                        <tr>
                            <td>
                                <div class="d-flex align-items-center gap-2">
                                    <div class="rounded-circle bg-primary-subtle text-primary border d-flex align-items-center justify-content-center fw-bold small" style="width: 36px; height: 36px; flex-shrink: 0;">
                                        {{ strtoupper(substr($user->name, 0, 1)) }}
                                    </div>
                                    <div>
                                        <div class="fw-semibold text-dark small">{{ $user->name }}</div>
                                        <div class="text-muted" style="font-size: 0.75rem;">{{ $user->email }}</div>
                                    </div>
                                </div>
                            </td>
                            <td class="small">{{ $user->phone ?: '—' }}</td>
                            <td>
                                @forelse ($user->roles as $role)
                                    <span class="badge {{ $role->name === 'super_admin' ? 'bg-danger-subtle text-danger' : ($role->name === 'admin' ? 'bg-primary-subtle text-primary' : ($role->name === 'field_officer' ? 'bg-info-subtle text-info' : 'bg-secondary-subtle text-secondary')) }} px-2 py-1 me-1">
                                        {{ ucwords(str_replace('_', ' ', $role->name)) }}
                                    </span>
                                @empty
                                    <span class="text-muted small">—</span>
                                @endforelse
                            </td>
                            <td>
                                @if ($user->areas->isNotEmpty())
                                    <div class="d-flex flex-wrap gap-1">
                                        @foreach ($user->areas as $area)
                                            <span class="badge bg-light text-dark border small" style="font-size: 0.72rem;">
                                                <i class="bi bi-geo-alt me-1 text-primary"></i>{{ $area->name }}
                                            </span>
                                        @endforeach
                                    </div>
                                @else
                                    <span class="text-muted small">—</span>
                                @endif
                            </td>
                            <td class="text-center">
                                @if ($user->hasRole('field_officer') || $user->members_count > 0)
                                    <span class="badge bg-light text-dark border px-2 py-1">{{ $user->members_count }}</span>
                                @else
                                    <span class="text-muted small">—</span>
                                @endif
                            </td>
                            <td class="text-center">
                                <span class="badge {{ $user->is_active ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger' }} px-2 py-1 rounded-pill">
                                    {{ $user->is_active ? __('Active') : __('Inactive') }}
                                </span>
                            </td>
                            <td class="text-muted small" style="font-size: 0.75rem;">
                                {{ $user->last_login_at?->format('d-m-Y H:i') ?? '—' }}
                            </td>
                            <td class="text-end">
                                <a href="{{ route('users.edit', $user) }}" class="btn btn-sm btn-outline-primary rounded-pill px-2 py-1" title="{{ __('Edit') }}">
                                    <i class="bi bi-pencil"></i>
                                </a>
                                @if ($user->id !== auth()->id())
                                    <form action="{{ route('users.destroy', $user) }}" method="POST" class="d-inline" data-confirm="{{ __('Delete user :name? This action cannot be undone.', ['name' => $user->name]) }}">
                                        @csrf @method('DELETE')
                                        <button class="btn btn-sm btn-outline-danger rounded-pill px-2 py-1" title="{{ __('Delete') }}">
                                            <i class="bi bi-trash"></i>
                                        </button>
                                    </form>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center text-muted py-5">{{ __('No users found.') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if ($users->hasPages())
        <div class="card-footer bg-white border-top py-3">
            {{ $users->links() }}
        </div>
    @endif
</div>
@endsection
