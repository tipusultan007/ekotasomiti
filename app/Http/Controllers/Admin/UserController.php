<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Area;
use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Spatie\Permission\Models\Role;

class UserController extends Controller
{
    public function __construct()
    {
        $this->middleware('can:manage users');
    }

    public function index(Request $request)
    {
        $query = User::with(['roles', 'areas'])->withCount('members')->inMyAreas();

        if ($request->filled('role')) {
            $role = $request->input('role');
            $query->whereHas('roles', fn ($q) => $q->where('name', $role));
        }

        if ($request->filled('area_id')) {
            $areaId = (int) $request->input('area_id');
            $query->whereHas('areas', fn ($q) => $q->where('areas.id', $areaId));
        }

        if ($request->filled('status')) {
            $query->where('is_active', $request->input('status') === 'active');
        }

        if ($request->filled('search')) {
            $term = trim($request->input('search'));
            $query->where(function ($q) use ($term) {
                $q->where('name', 'like', "%{$term}%")
                  ->orWhere('email', 'like', "%{$term}%")
                  ->orWhere('phone', 'like', "%{$term}%");
            });
        }

        $users = $query->orderBy('name')->paginate(20)->withQueryString();
        $roles = Role::orderBy('name')->get();
        $areas = Area::active()->orderBy('name')->get();

        return view('users.index', compact('users', 'roles', 'areas'));
    }

    public function create()
    {
        return view('users.form', [
            'user' => new User,
            'roles' => Role::orderBy('name')->get(),
            'areas' => Area::active()->orderBy('name')->get(),
        ]);
    }

    public function store(Request $request)
    {
        $data = $this->validateData($request);

        $user = User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'phone' => $data['phone'] ?? null,
            'password' => Hash::make($data['password']),
            'is_active' => $request->boolean('is_active', true),
        ]);

        if ($request->has('roles')) {
            $user->syncRoles($request->input('roles', []));
        }
        if ($request->has('areas')) {
            $user->syncAreasFrom($request->input('areas', []), auth()->user());
        }

        AuditLog::record('user.created', $user, [], $user->toArray());

        return redirect()->route('users.index')->with('success', __('User created successfully.'));
    }

    public function edit(User $user)
    {
        abort_unless($user->isVisibleTo(auth()->user()), 404);

        return view('users.form', [
            'user' => $user->load(['areas', 'roles', 'tokens' => fn ($q) => $q->latest('last_used_at')]),
            'roles' => Role::orderBy('name')->get(),
            'areas' => Area::active()->orderBy('name')->get(),
        ]);
    }

    public function update(Request $request, User $user)
    {
        abort_unless($user->isVisibleTo(auth()->user()), 404);

        $data = $this->validateData($request, $user->id);

        $before = $user->only(['name', 'email', 'phone', 'is_active']);

        $updateData = [
            'name' => $data['name'],
            'email' => $data['email'],
            'phone' => $data['phone'] ?? null,
            'is_active' => $request->boolean('is_active', true),
        ];

        if (filled($request->input('password'))) {
            $updateData['password'] = Hash::make($request->input('password'));
        }

        $user->update($updateData);

        // Deactivating a user or resetting their password signs out every device.
        if (! $user->is_active || isset($updateData['password'])) {
            $user->tokens()->delete();
        }

        if ($request->has('roles')) {
            $user->syncRoles($request->input('roles', []));
        }
        if ($request->has('areas')) {
            $user->syncAreasFrom($request->input('areas', []), auth()->user());
        }

        AuditLog::record('user.updated', $user, $before, $user->fresh()->only(['name', 'email', 'phone', 'is_active']));

        return redirect()->route('users.index')->with('success', __('User updated successfully.'));
    }

    public function destroy(User $user)
    {
        abort_unless($user->isVisibleTo(auth()->user()), 404);

        if ($user->id === auth()->id()) {
            return back()->with('error', __('You cannot delete your own account.'));
        }

        if ($user->members()->exists()) {
            return back()->with('error', __('User cannot be deleted because they have assigned members. Please reassign the members first.'));
        }

        AuditLog::record('user.deleted', $user, $user->toArray(), []);
        $user->tokens()->delete();
        $user->delete();

        return redirect()->route('users.index')->with('success', __('User deleted successfully.'));
    }

    /** Revoke one mobile device token (e.g. a lost or stolen phone). */
    public function revokeToken(User $user, int $token)
    {
        abort_unless($user->isVisibleTo(auth()->user()), 404);

        $record = $user->tokens()->whereKey($token)->firstOrFail();

        AuditLog::record('user.token_revoked', $user, ['device' => $record->name, 'token_id' => $record->id], []);
        $record->delete();

        return back()->with('success', __('Device :name has been signed out.', ['name' => $record->name]));
    }

    /** Revoke every mobile device token for the user. */
    public function revokeAllTokens(User $user)
    {
        abort_unless($user->isVisibleTo(auth()->user()), 404);

        $count = $user->tokens()->count();
        $user->tokens()->delete();

        AuditLog::record('user.tokens_revoked', $user, ['count' => $count], []);

        return back()->with('success', __('All mobile devices have been signed out.'));
    }

    protected function validateData(Request $request, ?int $userId = null): array
    {
        return $request->validate([
            'name' => 'required|string|max:255',
            'phone' => 'nullable|string|max:20',
            'email' => ['required', 'email', Rule::unique('users', 'email')->ignore($userId)],
            'password' => $userId ? 'nullable|string|min:6' : 'required|string|min:6',
            'is_active' => 'boolean',
            'roles' => 'nullable|array',
            'roles.*' => 'exists:roles,name',
            'areas' => 'nullable|array',
            'areas.*' => 'exists:areas,id',
        ]);
    }
}
