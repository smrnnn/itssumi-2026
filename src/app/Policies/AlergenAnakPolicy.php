<?php

namespace App\Policies;

use App\Models\User;
use App\Models\AlergenAnak;
use Illuminate\Auth\Access\HandlesAuthorization;

class AlergenAnakPolicy
{
    use HandlesAuthorization;

    /**
     * Determine whether the user can view any models.
     */
    public function viewAny(User $user): bool
    {
        return $user->can('view_any_alergen::anak');
    }

    /**
     * Determine whether the user can view the model.
     */
    public function view(User $user, AlergenAnak $alergenAnak): bool
    {
        return $user->can('view_alergen::anak');
    }

    /**
     * Determine whether the user can create models.
     */
    public function create(User $user): bool
    {
        return $user->can('create_alergen::anak');
    }

    /**
     * Determine whether the user can update the model.
     */
    public function update(User $user, AlergenAnak $alergenAnak): bool
    {
        return $user->can('update_alergen::anak');
    }

    /**
     * Determine whether the user can delete the model.
     */
    public function delete(User $user, AlergenAnak $alergenAnak): bool
    {
        return $user->can('delete_alergen::anak');
    }

    /**
     * Determine whether the user can bulk delete.
     */
    public function deleteAny(User $user): bool
    {
        return $user->can('delete_any_alergen::anak');
    }

    /**
     * Determine whether the user can permanently delete.
     */
    public function forceDelete(User $user, AlergenAnak $alergenAnak): bool
    {
        return $user->can('{{ ForceDelete }}');
    }

    /**
     * Determine whether the user can permanently bulk delete.
     */
    public function forceDeleteAny(User $user): bool
    {
        return $user->can('{{ ForceDeleteAny }}');
    }

    /**
     * Determine whether the user can restore.
     */
    public function restore(User $user, AlergenAnak $alergenAnak): bool
    {
        return $user->can('{{ Restore }}');
    }

    /**
     * Determine whether the user can bulk restore.
     */
    public function restoreAny(User $user): bool
    {
        return $user->can('{{ RestoreAny }}');
    }

    /**
     * Determine whether the user can replicate.
     */
    public function replicate(User $user, AlergenAnak $alergenAnak): bool
    {
        return $user->can('{{ Replicate }}');
    }

    /**
     * Determine whether the user can reorder.
     */
    public function reorder(User $user): bool
    {
        return $user->can('{{ Reorder }}');
    }
}
