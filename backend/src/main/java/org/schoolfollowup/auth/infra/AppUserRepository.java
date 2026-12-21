package org.schoolfollowup.auth.infra;

import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.auth.domain.AppUser;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

public interface AppUserRepository extends JpaRepository<AppUser, UUID> {

    Optional<AppUser> findByEmail(String email);

    Optional<AppUser> findByGoogleSub(String googleSub);

    /** Only the one column, so it never overwrites a concurrent change of the account. */
    @Modifying
    @Transactional
    @Query("update AppUser u set u.locale = :locale where u.id = :id")
    int changeLocale(@Param("id") UUID id, @Param("locale") String locale);
}
