<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Http\Request;

class AuditController extends Controller
{
    public function index(Request $request)
    {
        $this->authorize('view audit logs');

        $baseQuery = AuditLog::editOrDelete();

        $totalEdits = (clone $baseQuery)->where(function ($q) {
            $q->where('action', 'like', '%.updated')
              ->orWhere('action', 'like', '%.edited')
              ->orWhere('action', 'like', '%.closed')
              ->orWhere('action', 'like', '%.written_off')
              ->orWhere('action', 'like', '%.photo_updated')
              ->orWhere('action', 'like', '%.nominee_added')
              ->orWhere('action', 'like', '%.nominee_deleted')
              ->orWhere('action', 'like', '%reverse%')
              ->orWhereIn('action', ['edit', 'edited', 'update', 'updated', 'modify', 'modified']);
        })->count();

        $totalDeletes = (clone $baseQuery)->where(function ($q) {
            $q->where('action', 'like', '%.deleted')
              ->orWhere('action', 'like', '%.destroy%')
              ->orWhereIn('action', ['delete', 'deleted', 'destroy', 'destroy_permanent']);
        })->count();

        $query = clone $baseQuery;

        // Filter: Operation Type (all, edit, delete)
        if ($request->filled('type') && in_array($request->input('type'), ['edit', 'delete'], true)) {
            $type = $request->input('type');
            if ($type === 'delete') {
                $query->where(function ($q) {
                    $q->where('action', 'like', '%.deleted')
                      ->orWhere('action', 'like', '%.destroy%')
                      ->orWhereIn('action', ['delete', 'deleted', 'destroy', 'destroy_permanent']);
                });
            } else {
                $query->where(function ($q) {
                    $q->where('action', 'like', '%.updated')
                      ->orWhere('action', 'like', '%.edited')
                      ->orWhere('action', 'like', '%.closed')
                      ->orWhere('action', 'like', '%.written_off')
                      ->orWhere('action', 'like', '%.photo_updated')
                      ->orWhere('action', 'like', '%.nominee_added')
                      ->orWhere('action', 'like', '%.nominee_deleted')
                      ->orWhere('action', 'like', '%reverse%')
                      ->orWhereIn('action', ['edit', 'edited', 'update', 'updated', 'modify', 'modified']);
                });
            }
        }

        // Filter: Model / Module
        if ($request->filled('model')) {
            $m = $request->input('model');
            $query->where(function ($q) use ($m) {
                $q->where('model_type', 'like', "%{$m}%")
                  ->orWhere('action', 'like', "{$m}.%");
            });
        }

        // Filter: User / Officer
        if ($request->filled('user_id')) {
            $query->where('user_id', $request->input('user_id'));
        } elseif ($request->filled('user')) {
            $userTerm = trim($request->input('user'));
            $query->whereHas('user', function ($uq) use ($userTerm) {
                $uq->where('name', 'like', "%{$userTerm}%")
                   ->orWhere('email', 'like', "%{$userTerm}%")
                   ->orWhere('mobile', 'like', "%{$userTerm}%");
            });
        }

        // Filter: Date range
        if ($request->filled('date_from')) {
            $query->whereDate('created_at', '>=', $request->input('date_from'));
        }
        if ($request->filled('date_to')) {
            $query->whereDate('created_at', '<=', $request->input('date_to'));
        }
        if ($request->filled('date') && ! $request->filled('date_from')) {
            $query->whereDate('created_at', $request->input('date'));
        }

        // Search: keyword across action, entity, etc.
        if ($request->filled('search')) {
            $term = trim($request->input('search'));
            $query->where(function ($q) use ($term) {
                $q->where('action', 'like', "%{$term}%")
                  ->orWhere('model_type', 'like', "%{$term}%")
                  ->orWhere('model_id', 'like', "%{$term}%")
                  ->orWhere('before', 'like', "%{$term}%")
                  ->orWhere('after', 'like', "%{$term}%")
                  ->orWhere('ip_address', 'like', "%{$term}%");
            });
        }

        $logs = $query->with('user')->orderByDesc('id')->paginate(20)->withQueryString();

        $users = User::orderBy('name')->get(['id', 'name']);

        return view('audit.index', compact('logs', 'totalEdits', 'totalDeletes', 'users'));
    }
}
