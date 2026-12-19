package org.schoolfollowup.progress.domain;

import java.util.List;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.RangeSet;

/** Raw (unrounded) progress; {@code reached}, {@code nextNew} and {@code targetPercent} may be null. */
public record Progress(RangeSet memorized, double percent, Double targetPercent, AyahRange reached,
                       AyahRange nextNew, List<RevisionItem> needsRevision, List<HizbStatus> hizbs) {
}
