<?php

namespace App\Models;

use App\Models\Concerns\ScopedToUserAreas;
use Illuminate\Database\Eloquent\Model;

class MemberDocument extends Model
{
    use ScopedToUserAreas;

    /** How this model links to an area (see ScopedToUserAreas). */
    protected string $areaScope = 'member';

    protected $fillable = ['member_id', 'type', 'title', 'file_path', 'notes'];

    public function member(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(Member::class);
    }
}