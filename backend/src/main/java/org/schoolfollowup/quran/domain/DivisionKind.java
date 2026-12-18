package org.schoolfollowup.quran.domain;

public enum DivisionKind {
    JUZ(30), HIZB(60), THUMN(480), RUB(240);

    private final int expectedCount;

    DivisionKind(int expectedCount) {
        this.expectedCount = expectedCount;
    }

    public int expectedCount() {
        return expectedCount;
    }
}
