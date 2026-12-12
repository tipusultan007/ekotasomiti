<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AuditLog extends Model
{
    protected $fillable = [
        'user_id', 'action', 'model_type', 'model_id', 'before', 'after',
        'ip_address', 'user_agent',
    ];

    protected $casts = [
        'before' => 'array',
        'after' => 'array',
    ];

    protected $appends = [
        'operation_type', 'module_name', 'entity_label',
    ];

    public function user(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Determine if an action should be logged.
     * Only edit and delete operations are permitted.
     */
    public static function isLoggableAction(string $action): bool
    {
        $norm = strtolower(trim($action));

        // Delete actions
        if (str_ends_with($norm, '.deleted') ||
            str_ends_with($norm, '.destroy') ||
            str_ends_with($norm, '.destroyed') ||
            str_contains($norm, '_deleted') ||
            in_array($norm, ['delete', 'deleted', 'destroy', 'destroy_permanent'], true)) {
            return true;
        }

        // Edit / Update actions
        if (str_ends_with($norm, '.updated') ||
            str_ends_with($norm, '.edited') ||
            str_ends_with($norm, '.closed') ||
            str_ends_with($norm, '.written_off') ||
            str_ends_with($norm, '.photo_updated') ||
            str_ends_with($norm, '.nominee_added') ||
            str_ends_with($norm, '.nominee_deleted') ||
            str_contains($norm, 'reverse') ||
            in_array($norm, ['edit', 'edited', 'update', 'updated', 'modify', 'modified'], true)) {
            return true;
        }

        return false;
    }

    /**
     * Record an audit log entry for edit or delete only.
     */
    public static function record(
        string $action,
        ?Model $model = null,
        array $before = [],
        array $after = []
    ): ?self {
        if (! static::isLoggableAction($action)) {
            return null; // Ignore non-edit/non-delete actions
        }

        return static::create([
            'user_id' => auth()->id(),
            'action' => $action,
            'model_type' => $model ? $model::class : null,
            'model_id' => $model?->id,
            'before' => !empty($before) ? $before : null,
            'after' => !empty($after) ? $after : null,
            'ip_address' => request()->ip(),
            'user_agent' => request()->userAgent(),
        ]);
    }

    /**
     * Scope query to only edit and delete operations.
     */
    public function scopeEditOrDelete($query)
    {
        return $query->where(function ($q) {
            $q->where('action', 'like', '%.updated')
              ->orWhere('action', 'like', '%.edited')
              ->orWhere('action', 'like', '%.deleted')
              ->orWhere('action', 'like', '%.destroy%')
              ->orWhere('action', 'like', '%.closed')
              ->orWhere('action', 'like', '%.written_off')
              ->orWhere('action', 'like', '%.photo_updated')
              ->orWhere('action', 'like', '%.nominee_added')
              ->orWhere('action', 'like', '%.nominee_deleted')
              ->orWhere('action', 'like', '%reverse%')
              ->orWhereIn('action', ['edit', 'edited', 'update', 'updated', 'delete', 'deleted']);
        });
    }

    /**
     * Get normalized operation type: 'edit' or 'delete'.
     */
    public function getOperationTypeAttribute(): string
    {
        $norm = strtolower($this->action);
        if (str_contains($norm, 'delete') || str_contains($norm, 'destroy') || str_contains($norm, 'remove')) {
            return 'delete';
        }
        return 'edit';
    }

    /**
     * Get human-readable module/model name.
     */
    public function getModuleNameAttribute(): string
    {
        $type = class_basename($this->model_type ?? '');
        return match ($type) {
            'SavingsTransaction' => __('Savings Collection'),
            'LoanTransaction' => __('Loan Collection'),
            'Member' => __('Member'),
            'Loan' => __('Loan'),
            'SavingsAccount' => __('Savings Account'),
            'User' => __('User / Officer'),
            'Area' => __('Area'),
            'Expense' => __('Expense'),
            'Income' => __('Income'),
            'Fund' => __('Fund'),
            'SavingsProgram' => __('Savings Program'),
            'LoanProduct' => __('Loan Product'),
            'BankAccount' => __('Bank Account'),
            'Setting' => __('Settings'),
            default => $type ?: (str_contains($this->action, 'savings') ? __('Savings Collection') : (str_contains($this->action, 'loan') ? __('Loan Collection') : ucfirst(explode('.', $this->action)[0]))),
        };
    }

    /**
     * Get human-readable target entity identifier.
     */
    public function getEntityLabelAttribute(): string
    {
        $after = $this->after ?? [];
        $before = $this->before ?? [];
        $data = array_merge($before, $after);

        if (!empty($data['txn_no'])) {
            return (string) $data['txn_no'];
        }
        if (!empty($data['member_no'])) {
            return $data['member_no'] . (!empty($data['name']) ? ' — ' . $data['name'] : '');
        }
        if (!empty($data['loan_no'])) {
            return (string) $data['loan_no'];
        }
        if (!empty($data['account_no'])) {
            return (string) $data['account_no'];
        }
        if (!empty($data['name'])) {
            return (string) $data['name'];
        }
        if (!empty($data['code'])) {
            return (string) $data['code'];
        }

        return '#' . ($this->model_id ?? ($data['id'] ?? '—'));
    }

    /**
     * Get calculated differences between before and after.
     */
    public function getDiffAttribute(): array
    {
        $before = $this->before ?? [];
        $after = $this->after ?? [];

        $ignoredKeys = ['updated_at', 'created_at', 'deleted_at', 'remember_token', 'password'];

        if ($this->operation_type === 'delete') {
            $deleted = $before ?: $after;
            return collect($deleted)
                ->except($ignoredKeys)
                ->toArray();
        }

        // For Edit / Update
        $diff = [];
        $allKeys = array_unique(array_merge(array_keys($before), array_keys($after)));

        foreach ($allKeys as $key) {
            if (in_array($key, $ignoredKeys, true)) {
                continue;
            }
            $oldVal = $before[$key] ?? null;
            $newVal = $after[$key] ?? null;

            if ($oldVal != $newVal) {
                $diff[$key] = [
                    'old' => $oldVal,
                    'new' => $newVal,
                ];
            }
        }

        // If no explicit before captured, show the updated attributes
        if (empty($diff) && !empty($after)) {
            foreach ($after as $key => $newVal) {
                if (in_array($key, $ignoredKeys, true)) {
                    continue;
                }
                $diff[$key] = [
                    'old' => '—',
                    'new' => $newVal,
                ];
            }
        }

        return $diff;
    }
}
