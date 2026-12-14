<?php

namespace App\Models;

use App\Models\Area;
use App\Models\Member;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Spatie\Permission\Traits\HasRoles;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable, HasRoles;

    protected $fillable = [
        'name',
        'phone',
        'email',
        'password',
        'is_active',
        'last_login_at',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_active' => 'boolean',
            'last_login_at' => 'datetime',
        ];
    }

    public function areas(): BelongsToMany
    {
        return $this->belongsToMany(Area::class, 'user_area');
    }

    public function members(): HasMany
    {
        return $this->hasMany(Member::class, 'field_officer_id');
    }

    public function savingsAccounts(): HasMany
    {
        return $this->hasMany(SavingsAccount::class, 'field_officer_id');
    }

    public function loans(): HasMany
    {
        return $this->hasMany(Loan::class, 'field_officer_id');
    }

    public function canAccessMobileApp(): bool
    {
        if (! $this->is_active) {
            return false;
        }

        return $this->hasAnyRole([
            'super_admin',
            'admin',
            'manager',
            'cashier',
            'accountant',
            'field_officer',
        ]);
    }

    /** Cached result of restrictedAreaIds() for this request. */
    private ?array $restrictedAreas = null;

    private bool $restrictedAreasResolved = false;

    /**
     * The areas this user is limited to, or null when they may see every area.
     *
     * Any user with assigned areas sees only those areas across the whole site
     * (see Models\Concerns\ScopedToUserAreas), whatever their role, except the
     * super admin. A field officer with no areas sees nothing; other roles with
     * no areas see every area.
     */
    public function restrictedAreaIds(): ?array
    {
        if ($this->restrictedAreasResolved) {
            return $this->restrictedAreas;
        }
        $this->restrictedAreasResolved = true;

        if ($this->hasRole('super_admin')) {
            return $this->restrictedAreas = null;
        }

        // Read the pivot directly: the Area model is itself area-scoped.
        $assigned = \Illuminate\Support\Facades\DB::table('user_area')
            ->where('user_id', $this->id)
            ->pluck('area_id')
            ->map(fn ($id) => (int) $id)
            ->all();

        if ($assigned !== []) {
            return $this->restrictedAreas = $assigned;
        }

        return $this->restrictedAreas = $this->isFieldOfficer() ? [] : null;
    }

    public function isAreaRestricted(): bool
    {
        return $this->restrictedAreaIds() !== null;
    }

    /** Forget the cached areas (after the user's areas change). */
    public function forgetRestrictedAreas(): void
    {
        $this->restrictedAreasResolved = false;
        $this->restrictedAreas = null;
    }

    /**
     * Set this user's areas from a form filled in by $editor. An editor limited to
     * some areas can only add or remove those; the user's other areas are kept.
     */
    public function syncAreasFrom(array $requested, ?self $editor): void
    {
        $requested = array_map('intval', $requested);
        $allowed = $editor?->restrictedAreaIds();

        if ($allowed !== null) {
            $requested = array_values(array_intersect($requested, $allowed));
            $kept = \Illuminate\Support\Facades\DB::table('user_area')
                ->where('user_id', $this->id)
                ->whereNotIn('area_id', $allowed)
                ->pluck('area_id')
                ->map(fn ($id) => (int) $id)
                ->all();
            $requested = array_merge($requested, $kept);
        }

        $this->areas()->sync($requested);
        $this->forgetRestrictedAreas();
    }

    /** Whether $editor (limited to some areas) may manage this user. */
    public function isVisibleTo(self $editor): bool
    {
        return self::query()->inMyAreasOf($editor)->whereKey($this->getKey())->exists();
    }

    /** Ids of every area this user may see. */
    public function officerAreaIds(): array
    {
        return $this->restrictedAreaIds() ?? \App\Models\Area::withoutGlobalScope('user_areas')->pluck('id')->all();
    }

    /**
     * Active areas this user may see. Applies this user's own areas explicitly, so it
     * is right even before they are the logged-in user (API login response).
     */
    public function accessibleAreas()
    {
        $ids = $this->restrictedAreaIds();

        return \App\Models\Area::withoutGlobalScope('user_areas')
            ->when($ids !== null, fn ($q) => $q->whereIn('id', $ids))
            ->where('status', 'active')
            ->select('id', 'code', 'name')
            ->orderBy('name')
            ->get();
    }

    public function isFieldOfficer(): bool
    {
        return $this->hasRole('field_officer') && ! $this->hasAnyRole(['super_admin', 'admin', 'manager', 'cashier', 'accountant']);
    }

    public function primaryRole(): ?string
    {
        $priority = ['super_admin', 'admin', 'manager', 'cashier', 'accountant', 'field_officer'];
        foreach ($priority as $role) {
            if ($this->hasRole($role)) {
                return $role;
            }
        }

        return $this->getRoleNames()->first();
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    public function scopeOfficers($query)
    {
        return $query->role('field_officer')->inMyAreas();
    }

    /**
     * Users who share an area with the logged-in user (plus the user themself),
     * when the logged-in user is limited to assigned areas; everyone otherwise.
     */
    public function scopeInMyAreas($query)
    {
        $me = auth()->user();

        return $me instanceof self ? $this->scopeInMyAreasOf($query, $me) : $query;
    }

    public function scopeInMyAreasOf($query, self $me)
    {
        $ids = $me->restrictedAreaIds();
        if ($ids === null) {
            return $query;
        }

        return $query->where(fn ($q) => $q->whereKey($me->getKey())
            ->orWhereIn('users.id', \Illuminate\Support\Facades\DB::table('user_area')->select('user_id')->whereIn('area_id', $ids)));
    }
}