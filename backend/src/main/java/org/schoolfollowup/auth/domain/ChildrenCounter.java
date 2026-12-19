package org.schoolfollowup.auth.domain;

import java.util.UUID;

/** How many active students the user is linked to as a parent; implemented by the parents feature. */
public interface ChildrenCounter {

    int countChildren(UUID userId);
}
