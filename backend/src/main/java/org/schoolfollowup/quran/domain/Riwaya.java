package org.schoolfollowup.quran.domain;

import java.util.Optional;

public enum Riwaya {
    WARSH(DivisionKind.THUMN, 6214),
    HAFS(DivisionKind.RUB, 6236);

    private final DivisionKind smallDivision;
    private final int expectedAyahCount;

    Riwaya(DivisionKind smallDivision, int expectedAyahCount) {
        this.smallDivision = smallDivision;
        this.expectedAyahCount = expectedAyahCount;
    }

    public DivisionKind smallDivision() {
        return smallDivision;
    }

    public int expectedAyahCount() {
        return expectedAyahCount;
    }

    public static Optional<Riwaya> parse(String code) {
        if (code == null) {
            return Optional.empty();
        }
        for (Riwaya r : values()) {
            if (r.name().equalsIgnoreCase(code.trim())) {
                return Optional.of(r);
            }
        }
        return Optional.empty();
    }
}
