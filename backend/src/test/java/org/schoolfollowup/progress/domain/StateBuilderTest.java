package org.schoolfollowup.progress.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.infra.QuranCsvLoader;
import org.springframework.core.io.DefaultResourceLoader;

class StateBuilderTest {

    static final QuranStructure Q = QuranCsvLoader.load(Riwaya.WARSH, new DefaultResourceLoader());
    static final UUID GOOD = UUID.fromString("00000000-0000-0000-0000-0000000000a4");
    static final UUID WEAK = UUID.fromString("00000000-0000-0000-0000-0000000000a2");
    static final UUID FAIL = UUID.fromString("00000000-0000-0000-0000-0000000000a1");
    static final LocalDate DEC1 = LocalDate.of(2026, 12, 1);
    static final LocalDate DEC5 = LocalDate.of(2026, 12, 5);
    static final LocalDate DEC10 = LocalDate.of(2026, 12, 10);
    static final LocalDate DEC12 = LocalDate.of(2026, 12, 12);

    static EntryEvent ev(int n, EntryKind kind, int from, int to, LocalDate date, Instant recorded,
                         UUID level, boolean counts, boolean flags) {
        return new EntryEvent(id(n), kind, from, to,
            date, recorded, level, counts, flags);
    }

    static Instant at(LocalDate d) {
        return d.atTime(9, 0).toInstant(java.time.ZoneOffset.UTC);
    }

    static EntryEvent good(int n, EntryKind kind, int from, int to, LocalDate date) {
        return ev(n, kind, from, to, date, at(date), GOOD, true, false);
    }

    static UUID id(int n) {
        return UUID.fromString("00000000-0000-0000-0000-" + String.format("%012x", 0x100 + n));
    }

    @Test
    void newMemorizedAddsSegment() {
        List<SegmentState> s = StateBuilder.build(Q, List.of(good(1, EntryKind.NEW, 1, 20, DEC10)));
        assertThat(s).containsExactly(new SegmentState(1, 20, DEC10, null, GOOD, false, id(1)));
    }

    @Test
    void failedNewAddsNothing() {
        EntryEvent failed = ev(1, EntryKind.NEW, 1, 20, DEC10, at(DEC10), FAIL, false, false);
        assertThat(StateBuilder.build(Q, List.of(failed))).isEmpty();
    }

    @Test
    void revisionUpdatesOnlyMemorizedAyahs() {
        List<SegmentState> s = StateBuilder.build(Q, List.of(
            good(1, EntryKind.NEW, 1, 10, DEC1), good(2, EntryKind.REVISION, 5, 15, DEC5)));
        assertThat(s).containsExactly(
            new SegmentState(1, 4, DEC1, null, GOOD, false, id(1)),
            new SegmentState(5, 10, DEC1, DEC5, GOOD, false, id(2)));
    }

    @Test
    void failedRevisionKeepsMemorizedButFlags() {
        EntryEvent failed = ev(2, EntryKind.REVISION, 1, 10, DEC5, at(DEC5), FAIL, false, false);
        List<SegmentState> s = StateBuilder.build(Q, List.of(good(1, EntryKind.NEW, 1, 10, DEC1), failed));
        assertThat(s).containsExactly(new SegmentState(1, 10, DEC1, DEC5, FAIL, true, id(2)));
    }

    @Test
    void weakRevisionFlagsFromLevel() {
        EntryEvent weak = ev(2, EntryKind.REVISION, 1, 10, DEC5, at(DEC5), WEAK, true, true);
        List<SegmentState> s = StateBuilder.build(Q, List.of(good(1, EntryKind.NEW, 1, 10, DEC1), weak));
        assertThat(s).containsExactly(new SegmentState(1, 10, DEC1, DEC5, WEAK, true, id(2)));
    }

    @Test
    void baselineThenNew() {
        List<SegmentState> s = StateBuilder.build(Q, List.of(
            ev(1, EntryKind.BASELINE, 1, 100, DEC1, at(DEC1), null, true, false),
            good(2, EntryKind.NEW, 50, 120, DEC5)));
        assertThat(s).containsExactly(
            new SegmentState(1, 49, DEC1, null, null, false, id(1)),
            new SegmentState(50, 100, DEC1, DEC5, GOOD, false, id(2)),
            new SegmentState(101, 120, DEC5, null, GOOD, false, id(2)));
    }

    @Test
    void baselineOverAlreadyMemorizedKeepsDatesButResetsHistory() {
        EntryEvent weak = ev(1, EntryKind.NEW, 1, 10, DEC1, at(DEC1), WEAK, true, true);
        EntryEvent base = ev(2, EntryKind.BASELINE, 1, 20, DEC5, at(DEC5), null, true, false);
        assertThat(StateBuilder.build(Q, List.of(weak, base))).containsExactly(
            new SegmentState(1, 10, DEC1, null, null, false, id(2)),
            new SegmentState(11, 20, DEC5, null, null, false, id(2)));
    }

    @Test
    void adjacentRangesWithSameDateAndRatingSplitByEntryId() {
        List<SegmentState> s = StateBuilder.build(Q, List.of(
            good(1, EntryKind.NEW, 1, 5, DEC1), good(2, EntryKind.NEW, 6, 10, DEC1)));
        assertThat(s).containsExactly(
            new SegmentState(1, 5, DEC1, null, GOOD, false, id(1)),
            new SegmentState(6, 10, DEC1, null, GOOD, false, id(2)));
    }

    @Test
    void entryIdBreaksTiesWhenDateAndRecordedAtMatch() {
        EntryEvent a = ev(1, EntryKind.NEW, 1, 10, DEC1, at(DEC1), GOOD, true, false);
        EntryEvent b = ev(2, EntryKind.NEW, 1, 10, DEC1, at(DEC1), WEAK, true, true);
        SegmentState expected = new SegmentState(1, 10, DEC1, DEC1, WEAK, true, id(2));
        assertThat(StateBuilder.build(Q, List.of(b, a))).containsExactly(expected);
        assertThat(StateBuilder.build(Q, List.of(a, b))).containsExactly(expected);
    }

    @Test
    void replayOrderIsByDateNotUploadOrder() {
        // dated 10 Dec but recorded 19 Dec: must replay before the 12 Dec entry
        EntryEvent late = ev(1, EntryKind.NEW, 1, 10, DEC10, at(LocalDate.of(2026, 12, 19)), GOOD, true, false);
        EntryEvent early = ev(2, EntryKind.NEW, 1, 10, DEC12, at(DEC12), GOOD, true, false);
        List<SegmentState> s = StateBuilder.build(Q, List.of(early, late));
        assertThat(s).containsExactly(new SegmentState(1, 10, DEC10, DEC12, GOOD, false, id(2)));
    }

    @Test
    void sameDateOrdersByRecordedAt() {
        EntryEvent first = ev(1, EntryKind.NEW, 1, 10, DEC1, at(DEC1), GOOD, true, false);
        EntryEvent second = ev(2, EntryKind.NEW, 1, 10, DEC1, at(DEC1).plusSeconds(60), WEAK, true, true);
        List<SegmentState> s = StateBuilder.build(Q, List.of(second, first));
        assertThat(s).containsExactly(new SegmentState(1, 10, DEC1, DEC1, WEAK, true, id(2)));
    }

    @Test
    void segmentsSplitWhereHistoryDiffers() {
        List<SegmentState> s = StateBuilder.build(Q, List.of(
            good(1, EntryKind.NEW, 1, 20, DEC1), good(2, EntryKind.REVISION, 5, 10, DEC5)));
        assertThat(s).extracting(SegmentState::fromIdx, SegmentState::toIdx)
            .containsExactly(org.assertj.core.groups.Tuple.tuple(1, 4), org.assertj.core.groups.Tuple.tuple(5, 10),
                org.assertj.core.groups.Tuple.tuple(11, 20));
    }

    @Test
    void emptyHistoryEmptyState() {
        assertThat(StateBuilder.build(Q, List.of())).isEmpty();
    }

    @Test
    void rangeOutsideQuranIsABug() {
        assertThatThrownBy(() -> StateBuilder.build(Q, List.of(good(1, EntryKind.NEW, 6200, 6215, DEC1))))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
