package org.schoolfollowup.notifications.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.Collections;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.notifications.domain.NotificationText.Line;
import org.schoolfollowup.notifications.domain.NotificationText.Text;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.progress.domain.RangeFormatter;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranCsvLoader;
import org.schoolfollowup.roster.domain.TrackingUnit;
import org.schoolfollowup.sessions.domain.Attendance;
import org.springframework.core.io.DefaultResourceLoader;

class NotificationTextTest {

    private static final QuranStructure WARSH = QuranCsvLoader.load(Riwaya.WARSH, new DefaultResourceLoader());
    private static final LocalDate DATE = LocalDate.of(2026, 12, 17);

    private final NotificationText text = new NotificationText();

    private static String label(int from, int to) {
        return RangeFormatter.format(WARSH, TrackingUnit.SMALL, new AyahRange(from, to), AppLanguage.AR);
    }

    @Test
    void newAndRevisionBody() {
        // Al-Mulk 1-15 (Warsh idx 5219..5233) and the whole of hizb 60 (5924..6214), the M3 fixture ranges.
        List<Line> lines = List.of(
            new Line(EntryKind.NEW, label(5219, 5233), "ممتاز"),
            new Line(EntryKind.REVISION, label(5924, 6214), "جيد"));

        Text t = text.build(AppLanguage.AR, "زيد", "تحفيظ", Attendance.PRESENT, DATE, lines);

        assertThat(t.title()).isEqualTo("زيد — حصة تحفيظ");
        assertThat(t.body()).isEqualTo("حفظ: الملك 1–15 (ممتاز) · مراجعة: الحزب 60 (جيد)");
        assertThat(text.typeOf(Attendance.PRESENT)).isEqualTo(NotificationType.SESSION_RECORDED);
        assertThat(text.typeOf(Attendance.LATE)).isEqualTo(NotificationType.SESSION_RECORDED);
    }

    @Test
    void generalSubjectPresent() {
        Text t = text.build(AppLanguage.AR, "آمنة", "سيرة", Attendance.PRESENT, DATE, List.of());

        assertThat(t.title()).isEqualTo("آمنة — حصة سيرة");
        assertThat(t.body()).isEqualTo("حاضر");
    }

    @Test
    void lateNoEntries() {
        Text t = text.build(AppLanguage.AR, "زيد", "تحفيظ", Attendance.LATE, DATE, List.of());

        assertThat(t.title()).isEqualTo("زيد — حصة تحفيظ");
        assertThat(t.body()).isEqualTo("متأخر");
    }

    @Test
    void absentAndExcused() {
        Text absent = text.build(AppLanguage.AR, "زيد", "تحفيظ", Attendance.ABSENT, DATE, List.of());
        Text excused = text.build(AppLanguage.AR, "زيد", "دروس", Attendance.EXCUSED, DATE, List.of());

        assertThat(absent.title()).isEqualTo("زيد — غياب");
        assertThat(absent.body()).isEqualTo("غاب عن حصة تحفيظ يوم 2026-12-17");
        assertThat(excused.title()).isEqualTo("زيد — غياب");
        assertThat(excused.body()).isEqualTo("غاب بعذر عن حصة دروس يوم 2026-12-17");
        assertThat(text.typeOf(Attendance.ABSENT)).isEqualTo(NotificationType.ABSENT);
        assertThat(text.typeOf(Attendance.EXCUSED)).isEqualTo(NotificationType.ABSENT);
    }

    @Test
    void english() {
        Text session = text.build(AppLanguage.EN, "Zaid", "Memorization", Attendance.PRESENT, DATE, List.of(
            new Line(EntryKind.NEW, "Al-Mulk 1–15", "Excellent"), new Line(EntryKind.REVISION, "Hizb 60", null)));
        Text excused = text.build(AppLanguage.EN, "Zaid", "Sira", Attendance.EXCUSED, DATE, List.of());

        assertThat(session.title()).isEqualTo("Zaid — Memorization session");
        assertThat(session.body()).isEqualTo("New: Al-Mulk 1–15 (Excellent) · Revision: Hizb 60");
        assertThat(excused.title()).isEqualTo("Zaid — absence");
        assertThat(excused.body()).isEqualTo("Absent with an excuse from the Sira session on 2026-12-17");
        assertThat(text.build(AppLanguage.EN, "Zaid", "Sira", Attendance.LATE, DATE, List.of()).body())
            .isEqualTo("Late");
    }

    @Test
    void bodyTruncatedTo500() {
        List<Line> lines = Collections.nCopies(40, new Line(EntryKind.NEW, label(5219, 5233), "ممتاز"));

        Text t = text.build(AppLanguage.AR, "زيد", "تحفيظ", Attendance.PRESENT, DATE, lines);

        assertThat(t.body()).hasSize(500).endsWith("…").startsWith("حفظ: الملك 1–15 (ممتاز) · حفظ:");
        String full = String.join(" · ", Collections.nCopies(40, "حفظ: الملك 1–15 (ممتاز)"));
        assertThat(t.body()).isEqualTo(full.substring(0, 499) + "…");
    }

    @Test
    void cutNeverSplitsASurrogatePair() {
        // 498 letters, then an emoji (2 chars) whose high surrogate would be the last char kept by a naive cut.
        String body = "a".repeat(498) + "😀" + "bbb";

        String cut = NotificationText.cut(body, 500);

        assertThat(cut).isEqualTo("a".repeat(498) + "…");
        assertThat(cut.length()).isLessThanOrEqualTo(500);
        assertThat(NotificationText.cut("a".repeat(497) + "😀" + "bbb", 500)).isEqualTo("a".repeat(497) + "😀…");
    }
}
