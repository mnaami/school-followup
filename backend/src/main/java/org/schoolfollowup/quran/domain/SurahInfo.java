package org.schoolfollowup.quran.domain;

public record SurahInfo(int number, String nameAr, String nameLatin, String revelation,
                        int ayahCount, int firstIdx, int lastIdx) {
}
