<?php

namespace App\Models;

use App\Models\Concerns\ScopedToUserAreas;
use Illuminate\Database\Eloquent\Model;

class SavingsAccount extends Model
{
    use ScopedToUserAreas;

    protected $fillable = [
        'account_id', 'member_id', 'savings_program_id', 'area_id', 'field_officer_id',
        'opening_date', 'opening_balance', 'current_balance', 'min_deposit',
        'expected_deposit', 'status', 'closed_date', 'closing_reason', 'created_by',
    ];

    /** Always load the account so its number is at hand without extra queries. */
    protected $with = ['account'];

    protected $appends = ['account_no'];

    protected $hidden = ['legacy_account_no'];

    /** The shared account number ("00001"); a savings account has no number of its own. */
    public function getAccountNoAttribute(): string
    {
        return $this->account?->display_no ?? (string) ($this->attributes['legacy_account_no'] ?? '');
    }

    protected function casts(): array
    {
        return [
            'opening_date' => 'date',
            'closed_date' => 'date',
            'opening_balance' => 'decimal:2',
            'current_balance' => 'decimal:2',
            'min_deposit' => 'decimal:2',
            'expected_deposit' => 'decimal:2',
        ];
    }

    /** The member account (passbook) this product belongs to. */
    public function account(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Account::class);
    }

    public function member(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Member::class);
    }

    public function program(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(SavingsProgram::class, 'savings_program_id');
    }

    public function area(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Area::class);
    }

    public function fieldOfficer(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(User::class, 'field_officer_id');
    }

    public function transactions(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(SavingsTransaction::class);
    }

    public function withdrawals(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(SavingsWithdrawal::class);
    }

    /** Sort by the shared account number. */
    public function scopeOrderByAccountNo($query, string $direction = 'asc')
    {
        return $query->orderBy(
            Account::select('account_no')->whereColumn('accounts.id', $this->getTable() . '.account_id'),
            $direction
        );
    }

    /** Filter by an account number typed by a user ("1" or "00001"). */
    public function scopeWhereAccountNo($query, ?string $term)
    {
        return $query->whereHas('account', fn ($q) => $q->whereNumber($term));
    }

    public function scopeActive($query)
    {
        return $query->where('status', 'active');
    }
}