package org.schoolfollowup.quran.domain;

import org.schoolfollowup.common.i18n.AppLanguage;

public record SurahInfo(int number, String nameAr, String nameLatin, String revelation,
                        int ayahCount, int firstIdx, int lastIdx) {

    /** The Arabic name in Arabic, the Latin transliteration in any other language. */
    public String name(AppLanguage language) {
        return language == AppLanguage.AR ? nameAr : nameLatin;
    }
}
