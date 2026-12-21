package org.schoolfollowup.auth.domain;

import java.util.UUID;

/** How many ACTIVE institution memberships the user holds; implemented by the tenancy feature. */
public interface MembershipCounter {

    int activeMemberships(UUID userId);
}
