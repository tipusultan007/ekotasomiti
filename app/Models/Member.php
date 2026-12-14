<?php

namespace App\Models;

use App\Models\Concerns\ScopedToUserAreas;
use Illuminate\Database\Eloquent\Model;

class Member extends Model
{
    use ScopedToUserAreas;

    protected $fillable = [
        'membership_date', 'name', 'name_bn', 'father_husband_name',
        'mother_name', 'dob', 'gender', 'mobile', 'nid', 'address',
        'area_id', 'field_officer_id', 'occupation', 'photo_path', 'status',
        'notes', 'created_by',
    ];

    protected $appends = ['photo_url'];

    protected $hidden = ['legacy_member_no'];

    protected function casts(): array
    {
        return [
            'membership_date' => 'date',
            'dob' => 'date',
        ];
    }

    public function getPhotoUrlAttribute(): ?string
    {
        return $this->photo_path ? asset('storage/' . $this->photo_path) : null;
    }

    public function area(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Area::class);
    }

    public function fieldOfficer(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(User::class, 'field_officer_id');
    }

    public function creator(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function nominees(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(MemberNominee::class);
    }

    public function documents(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(MemberDocument::class);
    }

    public function accounts(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(Account::class);
    }

    /** The member's active account numbers, e.g. "00001, 00004" (replaces the old member number). */
    public function getAccountNumbersAttribute(): string
    {
        $accounts = $this->relationLoaded('accounts') ? $this->accounts : $this->accounts()->get();

        return $accounts->where('status', 'active')->sortBy('account_no')->pluck('display_no')->join(', ');
    }

    public function savingsAccounts(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(SavingsAccount::class);
    }

    public function loanApplications(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(LoanApplication::class);
    }

    public function loans(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(Loan::class);
    }

    public function scopeActive($query)
    {
        return $query->where('status', 'active');
    }
}