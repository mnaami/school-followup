package org.schoolfollowup.schedule.api;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.regex.Pattern;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.schedule.domain.Occurrence;
import org.schoolfollowup.schedule.domain.Occurrences;
import org.schoolfollowup.schedule.domain.Point;
import org.schoolfollowup.schedule.domain.PrayerCalendar;
import org.schoolfollowup.schedule.domain.Prayer;
import org.schoolfollowup.schedule.domain.Slot;

public final class ScheduleDtos {

    private static final Pattern HH_MM = Pattern.compile("([01][0-9]|2[0-3]):[0-5][0-9]");
    private static final DateTimeFormatter FORMAT = DateTimeFormatter.ofPattern("HH:mm");

    private ScheduleDtos() {}

    public record PointDto(
        @Nullable @Schema(description = "Clock time \"HH:mm\", whole minutes; exactly one of time and prayer") String time,
        @Nullable Prayer prayer) {

        public static PointDto from(Point p) {
            return new PointDto(p.time() == null ? null : p.time().format(FORMAT), p.prayer());
        }

        Point toDomain() {
            LocalTime parsed = null;
            if (time != null) {
                if (!HH_MM.matcher(time).matches()) {
                    throw new BadRequestException("time must be HH:mm");
                }
                parsed = LocalTime.parse(time);
            }
            return new Point(parsed, prayer);
        }
    }

    public record SlotDto(@Schema(description = "1 = Monday .. 7 = Sunday") int weekday, PointDto start,
                          @Nullable PointDto end) {

        public static SlotDto from(Slot s) {
            return new SlotDto(s.weekday(), PointDto.from(s.start()), s.end() == null ? null : PointDto.from(s.end()));
        }

        Slot toDomain() {
            if (start == null) {
                throw new BadRequestException("start is required");
            }
            return new Slot(weekday, start.toDomain(), end == null ? null : end.toDomain());
        }
    }

    /** One slot as the class page reads it: its next date and the hours that day (null: prayer without a wilaya). */
    public record ScheduledSlotDto(@Schema(description = "1 = Monday .. 7 = Sunday") int weekday, PointDto start,
                                   @Nullable PointDto end,
                                   @Schema(description = "The slot's next date, today included") LocalDate nextDate,
                                   @Nullable @Schema(description = "Calculated or clock start on nextDate, \"HH:mm\"")
                                   String startsAt,
                                   @Nullable @Schema(description = "Calculated or clock end on nextDate, \"HH:mm\"")
                                   String endsAt) {

        public static ScheduledSlotDto from(Occurrence o) {
            Slot s = o.slot();
            return new ScheduledSlotDto(s.weekday(), PointDto.from(s.start()),
                s.end() == null ? null : PointDto.from(s.end()), o.date(), hhmm(o.startsAt()), hhmm(o.endsAt()));
        }

        /** The slots in their given order, each with its own next occurrence from {@code today}. */
        public static List<ScheduledSlotDto> listOf(List<Slot> slots, PrayerCalendar calendar, LocalDate today) {
            return slots.stream().map(s -> from(Occurrences.nextOf(s, calendar, today))).toList();
        }
    }

    /** A slot on one date with its hours that day: {@code startsAt}/{@code endsAt} are null for a prayer without a wilaya. */
    public record OccurrenceDto(LocalDate date, @Schema(description = "1 = Monday .. 7 = Sunday") int weekday,
                                PointDto start, @Nullable PointDto end, @Nullable String startsAt,
                                @Nullable String endsAt) {

        public static OccurrenceDto from(Occurrence o) {
            Slot s = o.slot();
            return new OccurrenceDto(o.date(), s.weekday(), PointDto.from(s.start()),
                s.end() == null ? null : PointDto.from(s.end()), hhmm(o.startsAt()), hhmm(o.endsAt()));
        }
    }

    private static String hhmm(LocalTime t) {
        return t == null ? null : t.format(FORMAT);
    }

    public record ScheduleRequest(@Schema(description = "The whole weekly schedule; [] clears it. At most 14.") List<SlotDto> slots) {}
}
