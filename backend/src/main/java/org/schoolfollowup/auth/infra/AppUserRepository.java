package org.schoolfollowup.auth.infra;

import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.auth.domain.AppUser;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AppUserRepository extends JpaRepository<AppUser, UUID> {

    Optional<AppUser> findByEmail(String email);

    Optional<AppUser> findByGoogleSub(String googleSub);
}
