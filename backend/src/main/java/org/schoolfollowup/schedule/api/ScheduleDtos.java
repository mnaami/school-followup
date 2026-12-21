package org.schoolfollowup.schedule.api;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.regex.Pattern;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.schedule.domain.Point;
import org.schoolfollowup.schedule.domain.Prayer;
import org.schoolfollowup.schedule.domain.Slot;

public final class ScheduleDtos {

    private static final Pattern HH_MM = Pattern.compile("([01][0-9]|2[0-3]):[0-5][0-9]");
    private static final DateTimeFormatter FORMAT = DateTimeFormatter.ofPattern("HH:mm");

    private ScheduleDtos() {}

    public record PointDto(
        @Nullable @Schema(description = "Clock time \"HH:mm\", whole minutes; exactly one of time and prayer") String time,
        @Nullable Prayer prayer) {

        static PointDto from(Point p) {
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

    public record ScheduleRequest(@Schema(description = "The whole weekly schedule; [] clears it. At most 14.") List<SlotDto> slots) {}
}
