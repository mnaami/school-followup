package org.schoolfollowup.tenancy.domain;

import java.util.UUID;
import org.schoolfollowup.auth.domain.MembershipCounter;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/** The auth feature's view of the user's memberships, without auth depending on tenancy. */
@Component
public class MembershipCounts implements MembershipCounter {

    private final MembershipRepository memberships;

    public MembershipCounts(MembershipRepository memberships) {
        this.memberships = memberships;
    }

    @Override
    @Transactional(readOnly = true)
    public int activeMemberships(UUID userId) {
        return Math.toIntExact(memberships.countByUserIdAndStatus(userId, MembershipStatus.ACTIVE));
    }
}
