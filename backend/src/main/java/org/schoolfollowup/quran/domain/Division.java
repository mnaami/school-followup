package org.schoolfollowup.quran.domain;

public record Division(DivisionKind kind, int number, int startIdx, int endIdx) {
    public int ayahCount() {
        return endIdx - startIdx + 1;
    }
}
