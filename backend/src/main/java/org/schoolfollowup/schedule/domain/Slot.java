package org.schoolfollowup.schedule.domain;

import org.jspecify.annotations.Nullable;

/** One weekly slot of a class. {@code weekday} 1..7 is ISO Monday..Sunday; no end means open-ended. */
public record Slot(int weekday, Point start, @Nullable Point end) {}
