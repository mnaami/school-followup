package org.schoolfollowup.auth.api;

import java.util.UUID;
import org.schoolfollowup.auth.domain.AppUser;

/**
 * {@code childrenCount}: the active students the user is linked to as a parent. {@code membershipCount}: the user's
 * ACTIVE institution memberships. {@code locale}: the language the user chose ({@code ar} until then).
 */
public record MeDto(UUID id, String email, String displayName, boolean emailVerified, boolean platformAdmin,
                    int childrenCount, int membershipCount, String locale) {

    static MeDto from(AppUser u, int childrenCount, int membershipCount) {
        return new MeDto(u.getId(), u.getEmail(), u.getDisplayName(), u.isEmailVerified(), u.isPlatformAdmin(),
            childrenCount, membershipCount, u.getLanguage().code());
    }
}
