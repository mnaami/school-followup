package org.schoolfollowup.parents.api;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.schoolfollowup.parents.domain.ParentLinkService.LinkedParent;
import org.schoolfollowup.parents.domain.ParentLinkService.PendingParent;
import org.schoolfollowup.parents.domain.ParentLinkService.StudentParents;
import org.schoolfollowup.parents.domain.ParentLinkStatus;
import org.schoolfollowup.parents.domain.Relation;
import org.schoolfollowup.tenancy.domain.Invitation;

public final class ParentLinkDtos {

    private ParentLinkDtos() {}

    public record AddParentRequest(@NotBlank String email, @NotNull Relation relation) {}

    public record AddParentResult(ParentLinkStatus status) {}

    public record LinkedParentDto(UUID userId, String displayName, String email, Relation relation) {
        static LinkedParentDto from(LinkedParent p) {
            return new LinkedParentDto(p.user().getId(), p.user().getDisplayName(), p.user().getEmail(),
                p.link().getRelation());
        }
    }

    public record PendingParentDto(UUID invitationId, String email, Relation relation, Instant expiresAt) {
        static PendingParentDto from(PendingParent p) {
            Invitation i = p.invitation();
            return new PendingParentDto(i.getId(), i.getEmail(), p.relation(), i.getExpiresAt());
        }
    }

    public record StudentParentsResponse(List<LinkedParentDto> linked, List<PendingParentDto> pending) {
        static StudentParentsResponse from(StudentParents p) {
            return new StudentParentsResponse(p.linked().stream().map(LinkedParentDto::from).toList(),
                p.pending().stream().map(PendingParentDto::from).toList());
        }
    }
}
