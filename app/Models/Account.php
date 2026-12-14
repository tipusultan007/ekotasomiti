<?php

namespace App\Models;

use App\Models\Concerns\ScopedToUserAreas;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A member's account (passbook). Its number is unique inside its area, and one
 * account can hold several savings accounts and loans.
 */
class Account extends Model
{
    use ScopedToUserAreas;

    public const ACTIVE_LOAN_STATUSES = ['approved', 'disbursed', 'active', 'overdue'];

    public const OPEN_APPLICATION_STATUSES = ['draft', 'submitted', 'under_review', 'approved'];

    protected $fillable = [
        'member_id', 'area_id', 'account_no', 'status', 'opened_at', 'closed_at', 'notes', 'created_by',
    ];

    protected $appends = ['display_no'];

    protected function casts(): array
    {
        return [
            'account_no' => 'integer',
            'opened_at' => 'date',
            'closed_at' => 'date',
        ];
    }

    /** Zero-padded number as printed on passbooks, e.g. "00001". */
    public static function formatNumber(int|string|null $number): string
    {
        if ($number === null || $number === '') {
            return '';
        }

        return str_pad((string) (int) $number, self::numberLength(), '0', STR_PAD_LEFT);
    }

    private static ?int $numberLength = null;

    /** Padding length (setting `account_number_length`, default 5), read once per request. */
    public static function numberLength(): int
    {
        return self::$numberLength ??= max(1, (int) Setting::get('account_number_length', 5));
    }

    public function getDisplayNoAttribute(): string
    {
        return self::formatNumber($this->account_no);
    }

    /** Number with its area, for places where several areas are mixed: "College Road – 00001". */
    public function getLabelAttribute(): string
    {
        $area = $this->relationLoaded('area') ? $this->area : $this->area()->first();

        return trim(($area?->name ? $area->name . ' – ' : '') . $this->display_no);
    }

    public function member(): BelongsTo
    {
        return $this->belongsTo(Member::class);
    }

    public function area(): BelongsTo
    {
        return $this->belongsTo(Area::class);
    }

    public function savingsAccounts(): HasMany
    {
        return $this->hasMany(SavingsAccount::class);
    }

    public function loans(): HasMany
    {
        return $this->hasMany(Loan::class);
    }

    public function loanApplications(): HasMany
    {
        return $this->hasMany(LoanApplication::class);
    }

    public function scopeActive($query)
    {
        return $query->where('status', 'active');
    }

    /**
     * Filter by a number typed by a user ("1", "00001"); non-numeric input matches nothing.
     */
    public function scopeWhereNumber($query, ?string $term)
    {
        $digits = ltrim(trim((string) $term), '0');

        return ctype_digit($digits) && $digits !== ''
            ? $query->where('account_no', (int) $digits)
            : $query->whereRaw('1 = 0');
    }

    public function hasActiveProducts(): bool
    {
        return $this->savingsAccounts()->where('status', 'active')->exists()
            || $this->loans()->whereIn('status', self::ACTIVE_LOAN_STATUSES)->exists()
            || $this->loanApplications()->whereIn('status', self::OPEN_APPLICATION_STATUSES)->exists();
    }

    /** Short description of what the account holds, for pickers: "Daily Savings, Weekly Loan". */
    public function productSummary(): string
    {
        $savings = $this->savingsAccounts()->where('status', 'active')->with('program:id,name')->get()
            ->map(fn ($s) => $s->program?->name);
        $loans = $this->loans()->whereIn('status', self::ACTIVE_LOAN_STATUSES)->with('product:id,name')->get()
            ->map(fn ($l) => $l->product?->name);

        return $savings->merge($loans)->filter()->join(', ');
    }
}
