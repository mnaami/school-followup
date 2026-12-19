package org.schoolfollowup.auth.api;

import java.util.UUID;
import org.schoolfollowup.auth.domain.AppUser;

public record MeDto(UUID id, String email, String displayName, boolean emailVerified, boolean platformAdmin) {

    static MeDto from(AppUser u) {
        return new MeDto(u.getId(), u.getEmail(), u.getDisplayName(), u.isEmailVerified(), u.isPlatformAdmin());
    }
}
