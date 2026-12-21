package org.schoolfollowup.progress.domain;

import java.util.Optional;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.i18n.Messages;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.AyahRef;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.SurahInfo;
import org.schoolfollowup.roster.domain.TrackingUnit;

/**
 * Formats an ayah range as the label teachers and parents read, in their language. Pure and static; the Flutter app mirrors it
 * and checks itself against {@code fixtures/range-format.json}.
 */
public final class RangeFormatter {

    private static final String DASH = "–";
    private static final String SPACED_DASH = " " + DASH + " ";

    private RangeFormatter() {
    }

    public static String format(QuranStructure q, TrackingUnit unit, AyahRange r, AppLanguage lang) {
        if (r.from() < 1 || r.to() > q.ayahCount()) {
            throw new IllegalArgumentException(
                "Ayah range " + r.from() + ".." + r.to() + " outside 1.." + q.ayahCount());
        }
        if (unit == TrackingUnit.SURAH) {
            return wholeSurahs(q, r, lang).or(() -> divisions(q, unit, r, lang)).orElseGet(() -> ayahs(q, r, lang));
        }
        return divisions(q, unit, r, lang).or(() -> wholeSurahs(q, r, lang)).orElseGet(() -> ayahs(q, r, lang));
    }

    private static Optional<String> wholeSurahs(QuranStructure q, AyahRange r, AppLanguage lang) {
        AyahRef from = q.refOf(r.from());
        AyahRef to = q.refOf(r.to());
        if (from.ayah() != 1 || to.ayah() != q.surah(to.surah()).ayahCount()) {
            return Optional.empty();
        }
        if (from.surah() == to.surah()) {
            return Optional.of(wholeSurah(q.surah(from.surah()), lang));
        }
        return Optional.of(wholeSurah(q.surah(from.surah()), lang) + SPACED_DASH
            + wholeSurah(q.surah(to.surah()), lang));
    }

    private static Optional<String> divisions(QuranStructure q, TrackingUnit unit, AyahRange r, AppLanguage lang) {
        if (unit == TrackingUnit.JUZ) {
            Optional<String> juz = wholeDivisions(q, DivisionKind.JUZ, r)
                .map(d -> Messages.get(lang, "range.juz", range(d[0].number(), d[1].number())));
            if (juz.isPresent()) {
                return juz;
            }
        }
        Optional<String> hizb = wholeDivisions(q, DivisionKind.HIZB, r)
            .map(d -> Messages.get(lang, "range.hizb", range(d[0].number(), d[1].number())));
        if (hizb.isPresent()) {
            return hizb;
        }
        DivisionKind small = q.riwaya().smallDivision();
        int perHizb = small == DivisionKind.THUMN ? 8 : 4;
        String label = small == DivisionKind.THUMN ? "range.thumn" : "range.rub";
        return wholeDivisions(q, small, r).map(d -> {
            int h1 = (d[0].number() - 1) / perHizb + 1;
            int i1 = (d[0].number() - 1) % perHizb + 1;
            int h2 = (d[1].number() - 1) / perHizb + 1;
            int i2 = (d[1].number() - 1) % perHizb + 1;
            if (h1 == h2) {
                return Messages.get(lang, "range.hizb", h1) + Messages.get(lang, "list.separator")
                    + Messages.get(lang, label, range(i1, i2));
            }
            return Messages.get(lang, "range.hizb", h1) + " " + Messages.get(lang, label, i1) + SPACED_DASH
                + Messages.get(lang, "range.hizb", h2) + " " + Messages.get(lang, label, i2);
        });
    }

    /** First and last division of {@code kind} when the range starts on a division start and ends on a division end. */
    private static Optional<Division[]> wholeDivisions(QuranStructure q, DivisionKind kind, AyahRange r) {
        Division first = q.divisionContaining(kind, r.from());
        Division last = q.divisionContaining(kind, r.to());
        if (first.startIdx() == r.from() && last.endIdx() == r.to()) {
            return Optional.of(new Division[] {first, last});
        }
        return Optional.empty();
    }

    private static String range(int a, int b) {
        return a == b ? "" + a : a + DASH + b;
    }

    private static String wholeSurah(SurahInfo s, AppLanguage lang) {
        return Messages.get(lang, "range.surah", s.name(lang));
    }

    private static String ayahs(QuranStructure q, AyahRange r, AppLanguage lang) {
        AyahRef from = q.refOf(r.from());
        AyahRef to = q.refOf(r.to());
        SurahInfo s1 = q.surah(from.surah());
        if (from.surah() == to.surah()) {
            return s1.name(lang) + " " + range(from.ayah(), to.ayah());
        }
        return s1.name(lang) + " " + from.ayah() + SPACED_DASH + q.surah(to.surah()).name(lang) + " " + to.ayah();
    }
}
