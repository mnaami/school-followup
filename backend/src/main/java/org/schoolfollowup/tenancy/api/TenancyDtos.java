package org.schoolfollowup.tenancy.api;

import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.domain.Invitation;
import org.schoolfollowup.tenancy.domain.InvitationAudience;
import org.schoolfollowup.tenancy.domain.InvitationService;
import org.schoolfollowup.tenancy.domain.InstitutionService.MemberView;
import org.schoolfollowup.tenancy.domain.Role;
import org.jspecify.annotations.Nullable;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.media.ArraySchema;
import org.schoolfollowup.tenancy.domain.InstitutionKind;
import org.schoolfollowup.tenancy.domain.MembershipStatus;

public final class TenancyDtos {

    private TenancyDtos() {}

    public record InstitutionRequest(String name,
                                     @Schema(allowableValues = {"MOSQUE", "SCHOOL", "OTHER"}) String kind,
                                     @Nullable String city, @Nullable String timezone,
                                     @Nullable @Schema(allowableValues = {"WARSH", "HAFS"}) String defaultRiwaya,
                                     @Nullable Integer revisionIntervalDays) {}

    public record InstitutionResponse(UUID id, String name, InstitutionKind kind, @Nullable String city,
                                      String timezone,
                                      @Schema(allowableValues = {"WARSH", "HAFS"}) String defaultRiwaya,
                                      int revisionIntervalDays) {
        static InstitutionResponse from(Institution i) {
            return new InstitutionResponse(i.getId(), i.getName(), i.getKind(), i.getCity(), i.getTimezone(),
                i.getDefaultRiwaya(), i.getRevisionIntervalDays());
        }
    }

    public record InstitutionSummary(UUID id, String name, InstitutionKind kind, List<Role> roles) {
        static InstitutionSummary from(Institution i, Set<Role> roles) {
            return new InstitutionSummary(i.getId(), i.getName(), i.getKind(),
                roles.stream().sorted().toList());
        }
    }

    public record MemberResponse(UUID membershipId, UUID userId, String displayName, String email, List<Role> roles,
                                 MembershipStatus status) {
        static MemberResponse from(MemberView v) {
            return new MemberResponse(v.membership().getId(), v.membership().getUserId(), v.user().getDisplayName(),
                v.user().getEmail(), v.membership().getRoles().stream().sorted().toList(),
                v.membership().getStatus());
        }
    }

    public record MemberUpdateRequest(@ArraySchema(schema = @Schema(allowableValues = {"ADMIN", "TEACHER"})) List<String> roles,
                               @Schema(allowableValues = {"ACTIVE", "DISABLED"}) String status) {}

    public record InviteRequest(String email, @Schema(allowableValues = {"ADMIN", "TEACHER"}) String role) {}

    public record InvitationResponse(UUID id, String email, Role role, Instant expiresAt) {
        static InvitationResponse from(Invitation i) {
            return new InvitationResponse(i.getId(), i.getEmail(), i.getRole(), i.getExpiresAt());
        }
    }

    /** {@code role} is set for STAFF and null for PARENT. */
    public record InvitationPreview(InvitationAudience kind, @Nullable Role role, String institutionName,
                                    String email) {
        static InvitationPreview from(InvitationService.Preview p) {
            return new InvitationPreview(p.kind(), p.role(), p.institutionName(), p.email());
        }
    }

    public record AcceptInvitationResult(InvitationAudience kind, UUID institutionId) {
        static AcceptInvitationResult from(InvitationService.Accepted a) {
            return new AcceptInvitationResult(a.kind(), a.institutionId());
        }
    }
}
