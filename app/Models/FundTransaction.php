<?php

namespace App\Models;

use App\Models\Concerns\ScopedToUserAreas;
use Illuminate\Database\Eloquent\Model;

class FundTransaction extends Model
{
    use ScopedToUserAreas;

    /** How this model links to an area (see ScopedToUserAreas). */
    protected string $areaScope = 'member_or_none';

    protected $fillable = [
        'txn_no',
        'fund_id',
        'member_id',
        'savings_account_id',
        'savings_transaction_id',
        'loan_id',
        'loan_transaction_id',
        'type',
        'direction',
        'amount',
        'balance_after',
        'txn_date',
        'received_by',
        'created_by',
        'payment_method',
        'reference',
        'notes',
        'status',
        'reversed_txn_id',
    ];

    protected function casts(): array
    {
        return [
            'amount' => 'decimal:2',
            'balance_after' => 'decimal:2',
            'txn_date' => 'date',
        ];
    }

    public function fund(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Fund::class);
    }

    public function member(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Member::class);
    }

    public function savingsAccount(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(SavingsAccount::class);
    }

    public function savingsTransaction(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(SavingsTransaction::class);
    }

    public function loan(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Loan::class);
    }

    public function loanTransaction(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(LoanTransaction::class);
    }

    public function receiver(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(User::class, 'received_by');
    }

    public function creator(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function reversedBy(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(FundTransaction::class, 'reversed_txn_id');
    }
}

