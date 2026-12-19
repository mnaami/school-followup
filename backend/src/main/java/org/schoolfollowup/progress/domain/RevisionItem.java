package org.schoolfollowup.progress.domain;

import java.time.LocalDate;
import org.schoolfollowup.quran.domain.AyahRange;

public record RevisionItem(AyahRange range, LocalDate since, boolean weak) {
}
