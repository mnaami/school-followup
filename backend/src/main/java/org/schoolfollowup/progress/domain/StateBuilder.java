package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Objects;
import java.util.UUID;
import org.schoolfollowup.quran.domain.QuranStructure;

/** Replays Quran entries (by date, not upload order) into memorization segments. */
public final class StateBuilder {

    private static final Comparator<EntryEvent> REPLAY_ORDER = Comparator
        .comparing(EntryEvent::entryDate)
        .thenComparing(EntryEvent::recordedAt)
        .thenComparing(EntryEvent::entryId);

    private StateBuilder() {
    }

    public static List<SegmentState> build(QuranStructure q, List<EntryEvent> events) {
        int n = q.ayahCount();
        LocalDate[] memorizedOn = new LocalDate[n + 1];
        LocalDate[] revisedOn = new LocalDate[n + 1];
        UUID[] rating = new UUID[n + 1];
        boolean[] flags = new boolean[n + 1];
        UUID[] entry = new UUID[n + 1];

        List<EntryEvent> ordered = new ArrayList<>(events);
        for (EntryEvent e : ordered) {
            if (e.fromIdx() < 1 || e.toIdx() < e.fromIdx() || e.toIdx() > n) {
                throw new IllegalArgumentException("Entry " + e.entryId() + " range " + e.fromIdx() + ".."
                    + e.toIdx() + " is outside 1.." + n);
            }
        }
        ordered.sort(REPLAY_ORDER);

        for (EntryEvent e : ordered) {
            LocalDate date = e.entryDate();
            for (int i = e.fromIdx(); i <= e.toIdx(); i++) {
                boolean known = memorizedOn[i] != null;
                switch (e.kind()) {
                    case BASELINE -> {
                        if (!known) {
                            memorizedOn[i] = date;
                        }
                        rating[i] = null;
                        flags[i] = false;
                        entry[i] = e.entryId();
                    }
                    case NEW -> {
                        if (!e.countsAsMemorized()) {
                            continue;
                        }
                        if (known) {
                            revisedOn[i] = date;
                        } else {
                            memorizedOn[i] = date;
                        }
                        rating[i] = e.ratingLevelId();
                        flags[i] = e.flagsRevision();
                        entry[i] = e.entryId();
                    }
                    case REVISION -> {
                        if (!known) {
                            continue;
                        }
                        revisedOn[i] = date;
                        rating[i] = e.ratingLevelId();
                        flags[i] = e.flagsRevision() || !e.countsAsMemorized();
                        entry[i] = e.entryId();
                    }
                }
            }
        }

        List<SegmentState> out = new ArrayList<>();
        int start = 0;
        for (int i = 1; i <= n + 1; i++) {
            boolean continues = i <= n && start != 0 && memorizedOn[i] != null && sameHistory(
                start, i, memorizedOn, revisedOn, rating, flags, entry);
            if (continues) {
                continue;
            }
            if (start != 0) {
                out.add(new SegmentState(start, i - 1, memorizedOn[start], revisedOn[start], rating[start],
                    flags[start], entry[start]));
                start = 0;
            }
            if (i <= n && memorizedOn[i] != null) {
                start = i;
            }
        }
        return out;
    }

    private static boolean sameHistory(int a, int b, LocalDate[] memorizedOn, LocalDate[] revisedOn,
                                       UUID[] rating, boolean[] flags, UUID[] entry) {
        return Objects.equals(memorizedOn[a], memorizedOn[b]) && Objects.equals(revisedOn[a], revisedOn[b])
            && Objects.equals(rating[a], rating[b]) && flags[a] == flags[b]
            && Objects.equals(entry[a], entry[b]);
    }
}
