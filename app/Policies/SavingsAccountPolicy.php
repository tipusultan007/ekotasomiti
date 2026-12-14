<?php

namespace App\Policies;

use App\Models\User;

class SavingsAccountPolicy extends PermissionPolicy
{
    protected function permission(User $user): bool
    {
        return $user->can('manage savings accounts') || $user->can('make deposits');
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

    public function update(User $user, mixed $model): bool
    {
        if (! $user->can('manage savings accounts')) {
            return false;
        }

        if ($user->isAreaRestricted()) {
            return in_array((int) $model->area_id, $user->restrictedAreaIds(), true);
        }

        return true;
    }

    public function delete(User $user, mixed $model): bool
    {
        if (! $user->can('manage savings accounts')) {
            return false;
        }

        if ($user->isAreaRestricted()) {
            return in_array((int) $model->area_id, $user->restrictedAreaIds(), true);
        }

        return true;
    }
}