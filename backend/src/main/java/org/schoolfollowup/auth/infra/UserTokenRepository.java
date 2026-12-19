package org.schoolfollowup.auth.infra;

import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.auth.domain.UserToken;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserTokenRepository extends JpaRepository<UserToken, UUID> {

    Optional<UserToken> findByTokenHash(String tokenHash);
}
