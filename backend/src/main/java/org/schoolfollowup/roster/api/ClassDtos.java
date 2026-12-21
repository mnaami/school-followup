package org.schoolfollowup.roster.api;

import java.util.List;
import java.util.UUID;
import org.schoolfollowup.roster.domain.ClassService.ClassView;
import org.schoolfollowup.schedule.api.ScheduleDtos.ScheduledSlotDto;
import org.jspecify.annotations.Nullable;

public final class ClassDtos {

    private ClassDtos() {}

    public record ClassRequest(String name, @Nullable String subjectHint) {}

    public record TeachersRequest(List<UUID> userIds) {}

    public record ClassResponse(UUID id, String name, @Nullable String subjectHint, boolean archived, List<UUID> teacherIds,
                                long studentCount,
                                List<ScheduledSlotDto> schedule) {
        public static ClassResponse from(ClassView v, List<ScheduledSlotDto> schedule) {
            var g = v.group();
            return new ClassResponse(g.getId(), g.getName(), g.getSubjectHint(), g.isArchived(),
                v.teacherIds().stream().sorted().toList(), v.studentCount(), schedule);
        }
    }
}
