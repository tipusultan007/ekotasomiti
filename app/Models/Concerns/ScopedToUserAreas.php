<?php

namespace App\Models\Concerns;

use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

/**
 * Limits a model to the logged-in user's assigned areas, everywhere on the site.
 *
 * A user with assigned areas (any role except super admin) sees only records in those
 * areas: lists, searches, dropdowns, reports, record pages (other areas give 404) and
 * the API. Saving a record into another area is refused (403).
 *
 * The model says how it links to an area with `$areaScope`:
 *   'column' (default)  – it has its own `area_id`
 *   'member'            – via `member_id` → members.area_id
 *   'member_or_none'    – like 'member', but rows with no member stay visible (office funds)
 *   'loan'              – via `loan_id` → loans.area_id
 *   'loan_application'  – via `loan_application_id` → loan_applications.area_id
 *   'officer'           – via `field_officer_id` → officers assigned to those areas
 *   'self'              – the model is the area itself (Area)
 *
 * Code that must look across all areas (e.g. account-number uniqueness) uses
 * `withoutGlobalScope('user_areas')`.
 */
trait ScopedToUserAreas
{
    public static function bootScopedToUserAreas(): void
    {
        static::addGlobalScope('user_areas', function (Builder $query) {
            $ids = static::currentUserAreaRestriction();
            if ($ids === null) {
                return;
            }

            $model = $query->getModel();
            $mode = $model->areaScope ?? 'column';

            match ($mode) {
                'self' => $query->whereIn($model->qualifyColumn($model->getKeyName()), $ids),
                'officer' => $query->whereIn($model->qualifyColumn('field_officer_id'), DB::table('user_area')->select('user_id')->whereIn('area_id', $ids)),
                'member' => $query->whereIn($model->qualifyColumn('member_id'), static::idsInAreas('members', $ids)),
                'member_or_none' => $query->where(fn ($q) => $q->whereNull($model->qualifyColumn('member_id'))
                    ->orWhereIn($model->qualifyColumn('member_id'), static::idsInAreas('members', $ids))),
                'loan' => $query->whereIn($model->qualifyColumn('loan_id'), static::idsInAreas('loans', $ids)),
                'loan_application' => $query->whereIn($model->qualifyColumn('loan_application_id'), static::idsInAreas('loan_applications', $ids)),
                default => $query->whereIn($model->qualifyColumn('area_id'), $ids),
            };
        });

        static::saving(function ($model) {
            if (($model->areaScope ?? 'column') !== 'column') {
                return;
            }

            $ids = static::currentUserAreaRestriction();
            if ($ids !== null && ! in_array((int) $model->area_id, $ids, true)) {
                throw new AuthorizationException(__('You can only work with records in your assigned areas.'));
            }
        });
    }

    /** Area ids the logged-in user is limited to, or null when they may see every area. */
    protected static function currentUserAreaRestriction(): ?array
    {
        $user = Auth::user();

        return $user instanceof User ? $user->restrictedAreaIds() : null;
    }

    /**
     * Ids of $table rows in the given areas, wrapped in a derived table so MySQL also
     * accepts it inside an UPDATE/DELETE on that same table (error 1093 otherwise,
     * e.g. `Loan::whereHas('schedules')->update()`).
     */
    private static function idsInAreas(string $table, array $areaIds): \Illuminate\Database\Query\Builder
    {
        return DB::query()
            ->fromSub(DB::table($table)->select('id')->whereIn('area_id', $areaIds), 'area_scoped_' . $table)
            ->select('id');
    }
}
