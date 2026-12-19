package org.schoolfollowup.tenancy.api;

import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.domain.InstitutionService.MemberView;
import org.schoolfollowup.tenancy.domain.Role;

public final class TenancyDtos {

    private TenancyDtos() {}

    public record InstitutionRequest(String name, String kind, String city, String timezone, String defaultRiwaya,
                                     Integer revisionIntervalDays) {}

    public record InstitutionResponse(UUID id, String name, String kind, String city, String timezone,
                                      String defaultRiwaya, int revisionIntervalDays) {
        static InstitutionResponse from(Institution i) {
            return new InstitutionResponse(i.getId(), i.getName(), i.getKind().name(), i.getCity(), i.getTimezone(),
                i.getDefaultRiwaya(), i.getRevisionIntervalDays());
        }
    }

    public record InstitutionSummary(UUID id, String name, String kind, List<String> roles) {
        static InstitutionSummary from(Institution i, Set<Role> roles) {
            return new InstitutionSummary(i.getId(), i.getName(), i.getKind().name(),
                roles.stream().map(Role::name).sorted().toList());
        }
    }

    public record MemberResponse(UUID membershipId, UUID userId, String displayName, String email, List<String> roles,
                                 String status) {
        static MemberResponse from(MemberView v) {
            return new MemberResponse(v.membership().getId(), v.membership().getUserId(), v.user().getDisplayName(),
                v.user().getEmail(), v.membership().getRoles().stream().map(Role::name).sorted().toList(),
                v.membership().getStatus().name());
        }
    }

    public record MemberUpdateRequest(List<String> roles, String status) {}
}
