package org.schoolfollowup.quran.api;

import org.schoolfollowup.quran.domain.SurahInfo;

/** Surah entry of the structure contract; {@code firstIdx}/{@code lastIdx} are 1-based global ayah indexes. */
public record SurahDto(int number, String nameAr, String nameLatin, String revelation,
                       int ayahCount, int firstIdx, int lastIdx) {

    public static SurahDto from(SurahInfo s) {
        return new SurahDto(s.number(), s.nameAr(), s.nameLatin(), s.revelation(),
            s.ayahCount(), s.firstIdx(), s.lastIdx());
    }
}
