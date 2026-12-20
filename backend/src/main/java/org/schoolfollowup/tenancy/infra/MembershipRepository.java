package org.schoolfollowup.tenancy.infra;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.schoolfollowup.tenancy.domain.Membership;
import org.schoolfollowup.tenancy.domain.MembershipStatus;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MembershipRepository extends JpaRepository<Membership, UUID> {

    Optional<Membership> findByInstitutionIdAndUserIdAndStatus(UUID institutionId, UUID userId, MembershipStatus status);

    Optional<Membership> findByInstitutionIdAndUserId(UUID institutionId, UUID userId);

    Optional<Membership> findByIdAndInstitutionId(UUID id, UUID institutionId);

    List<Membership> findByUserIdAndStatus(UUID userId, MembershipStatus status);

    long countByUserIdAndStatus(UUID userId, MembershipStatus status);

    List<Membership> findByInstitutionId(UUID institutionId);
}
