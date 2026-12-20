package org.schoolfollowup.parents.domain;

import java.io.Serializable;
import java.util.UUID;

/** Primary key of {@link ParentLink}. */
public record ParentLinkId(UUID parentUserId, UUID studentId) implements Serializable {}
