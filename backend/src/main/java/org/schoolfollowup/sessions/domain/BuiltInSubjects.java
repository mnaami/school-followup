package org.schoolfollowup.sessions.domain;

import java.util.UUID;

/** Ids of the subjects seeded by changeset 007 (institution_id is null). */
public final class BuiltInSubjects {

    public static final UUID QURAN_ID = UUID.fromString("00000000-0000-7000-8000-000000000001");
    public static final UUID LESSON_ID = UUID.fromString("00000000-0000-7000-8000-000000000002");
    public static final UUID SIRA_ID = UUID.fromString("00000000-0000-7000-8000-000000000003");

    private BuiltInSubjects() {}
}
