package org.schoolfollowup.parents.domain;

import java.util.UUID;

/** Published inside the transaction that removes a parent's link to a student. */
public record ParentUnlinked(UUID parentUserId, UUID studentId) {}
