package org.schoolfollowup.progress.domain;

import java.util.Optional;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.AyahRef;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.SurahInfo;
import org.schoolfollowup.roster.domain.TrackingUnit;

/**
 * Formats an ayah range as the Arabic label teachers and parents read. Pure and static; the Flutter app mirrors it
 * and checks itself against {@code fixtures/range-format.json}.
 */
public final class RangeFormatter {

    private static final String DASH = "–";
    private static final String SPACED_DASH = " " + DASH + " ";
    private static final String COMMA = "، ";

    private RangeFormatter() {
    }

    public static String format(QuranStructure q, TrackingUnit unit, AyahRange r) {
        if (r.from() < 1 || r.to() > q.ayahCount()) {
            throw new IllegalArgumentException(
                "Ayah range " + r.from() + ".." + r.to() + " outside 1.." + q.ayahCount());
        }
        if (unit == TrackingUnit.SURAH) {
            return wholeSurahs(q, r).or(() -> divisions(q, unit, r)).orElseGet(() -> ayahs(q, r));
        }
        return divisions(q, unit, r).or(() -> wholeSurahs(q, r)).orElseGet(() -> ayahs(q, r));
    }

    private static Optional<String> wholeSurahs(QuranStructure q, AyahRange r) {
        AyahRef from = q.refOf(r.from());
        AyahRef to = q.refOf(r.to());
        if (from.ayah() != 1 || to.ayah() != q.surah(to.surah()).ayahCount()) {
            return Optional.empty();
        }
        if (from.surah() == to.surah()) {
            return Optional.of("سورة " + q.surah(from.surah()).nameAr());
        }
        return Optional.of("سورة " + q.surah(from.surah()).nameAr() + SPACED_DASH
            + "سورة " + q.surah(to.surah()).nameAr());
    }

    private static Optional<String> divisions(QuranStructure q, TrackingUnit unit, AyahRange r) {
        if (unit == TrackingUnit.JUZ) {
            Optional<String> juz = wholeDivisions(q, DivisionKind.JUZ, r)
                .map(d -> range("الجزء ", d[0].number(), d[1].number()));
            if (juz.isPresent()) {
                return juz;
            }
        }
        Optional<String> hizb = wholeDivisions(q, DivisionKind.HIZB, r)
            .map(d -> range("الحزب ", d[0].number(), d[1].number()));
        if (hizb.isPresent()) {
            return hizb;
        }
        DivisionKind small = q.riwaya().smallDivision();
        int perHizb = small == DivisionKind.THUMN ? 8 : 4;
        String label = small == DivisionKind.THUMN ? "الثمن" : "الربع";
        return wholeDivisions(q, small, r).map(d -> {
            int h1 = (d[0].number() - 1) / perHizb + 1;
            int i1 = (d[0].number() - 1) % perHizb + 1;
            int h2 = (d[1].number() - 1) / perHizb + 1;
            int i2 = (d[1].number() - 1) % perHizb + 1;
            if (h1 == h2) {
                return "الحزب " + h1 + COMMA + range(label + " ", i1, i2);
            }
            return "الحزب " + h1 + " " + label + " " + i1 + SPACED_DASH + "الحزب " + h2 + " " + label + " " + i2;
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

    private static String range(String prefix, int a, int b) {
        return a == b ? prefix + a : prefix + a + DASH + b;
    }

    private static String ayahs(QuranStructure q, AyahRange r) {
        AyahRef from = q.refOf(r.from());
        AyahRef to = q.refOf(r.to());
        SurahInfo s1 = q.surah(from.surah());
        if (from.surah() == to.surah()) {
            return s1.nameAr() + " " + range("", from.ayah(), to.ayah());
        }
        return s1.nameAr() + " " + from.ayah() + SPACED_DASH + q.surah(to.surah()).nameAr() + " " + to.ayah();
    }
}
