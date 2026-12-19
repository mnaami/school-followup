package org.schoolfollowup.tenancy.domain;

import java.util.UUID;

/** Published inside the transaction that creates an institution. */
public record InstitutionCreated(UUID institutionId) {}
