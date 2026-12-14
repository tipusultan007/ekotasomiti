<?php

namespace App\Policies;

use App\Models\User;

class LoanApplicationPolicy extends PermissionPolicy
{
    protected function permission(User $user): bool
    {
        return $user->can('manage loan applications');
    }

    public function view(User $user, mixed $model): bool
    {
        if (! $this->permission($user)) {
            return false;
        }

        if ($user->isAreaRestricted()) {
            return in_array((int) $model->area_id, $user->restrictedAreaIds(), true);
        }

        return true;
    }

    public function create(User $user): bool
    {
        return $user->can('manage loan applications');
    }

    public function update(User $user, mixed $model): bool
    {
        if (! $user->can('manage loan applications')) {
            return false;
        }

        if ($user->isAreaRestricted()) {
            return in_array((int) $model->area_id, $user->restrictedAreaIds(), true);
        }

        return true;
    }

    public function delete(User $user, mixed $model): bool
    {
        if (! $user->can('manage loan applications')) {
            return false;
        }

        if ($user->isAreaRestricted()) {
            return in_array((int) $model->area_id, $user->restrictedAreaIds(), true);
        }

        return true;
    }
}