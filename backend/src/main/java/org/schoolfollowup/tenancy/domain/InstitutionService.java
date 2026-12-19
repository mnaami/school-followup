package org.schoolfollowup.tenancy.domain;

import java.time.Clock;
import java.time.DateTimeException;
import java.time.ZoneId;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.domain.AuthService;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.schoolfollowup.tenancy.infra.InvitationRepository;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class InstitutionService {

    static final String DEFAULT_TIMEZONE = "Africa/Algiers";
    static final int MAX_TEXT = 200;
    static final int DEFAULT_REVISION_INTERVAL_DAYS = 14;

    /** Raw, unvalidated institution input; optional fields may be null. */
    public record Draft(String name, String kind, String city, String timezone, String defaultRiwaya,
                        Integer revisionIntervalDays) {}

    public record MemberView(Membership membership, AppUser user) {}

    private final InstitutionRepository institutions;
    private final MembershipRepository memberships;
    private final AppUserRepository users;
    private final InvitationRepository invitations;
    private final Clock clock;
    private final ApplicationEventPublisher events;

    public InstitutionService(InstitutionRepository institutions, MembershipRepository memberships,
                              AppUserRepository users, InvitationRepository invitations, Clock clock,
                              ApplicationEventPublisher events) {
        this.events = events;
        this.invitations = invitations;
        this.institutions = institutions;
        this.memberships = memberships;
        this.users = users;
        this.clock = clock;
    }

    @Transactional
    public Institution create(UUID creatorId, Draft draft) {
        var institution = new Institution(creatorId, clock.instant());
        apply(institution, draft);
        institutions.save(institution);
        memberships.save(new Membership(institution.getId(), creatorId, Set.of(Role.ADMIN, Role.TEACHER)));
        events.publishEvent(new InstitutionCreated(institution.getId()));
        return institution;
    }

    /** The caller's ACTIVE memberships with their institutions. */
    @Transactional(readOnly = true)
    public List<Map.Entry<Institution, Set<Role>>> listFor(UUID userId) {
        var active = memberships.findByUserIdAndStatus(userId, MembershipStatus.ACTIVE);
        Map<UUID, Institution> byId = institutions.findAllById(active.stream().map(Membership::getInstitutionId).toList())
            .stream().collect(Collectors.toMap(Institution::getId, Function.identity()));
        return active.stream()
            .map(m -> Map.entry(byId.get(m.getInstitutionId()), m.getRoles()))
            .sorted(Map.Entry.comparingByKey(java.util.Comparator.comparing(Institution::getName)))
            .toList();
    }

    @Transactional(readOnly = true)
    public Institution get(UUID institutionId) {
        return institutions.findById(institutionId).orElseThrow(() -> new NotFoundException("Institution not found"));
    }

    @Transactional
    public Institution update(UUID institutionId, Draft draft) {
        Institution institution = institutions.findByIdForUpdate(institutionId)
            .orElseThrow(() -> new NotFoundException("Institution not found"));
        String before = institution.getDefaultRiwaya();
        apply(institution, draft);
        if (!institution.getDefaultRiwaya().equals(before)) {
            if (institutions.hasEntriesOfStudentsUsingDefaultRiwaya(institutionId)) {
                throw new BadRequestException("Default riwaya cannot change while students using it have Quran entries");
            }
            // A target range is numbered in the riwaya it was entered in and may not fit the new one.
            if (institutions.hasTargetsOfStudentsUsingDefaultRiwaya(institutionId)) {
                throw new BadRequestException("Default riwaya cannot change while students using it have a target range");
            }
        }
        return institution;
    }

    @Transactional(readOnly = true)
    public List<MemberView> members(UUID institutionId) {
        var list = memberships.findByInstitutionId(institutionId);
        Map<UUID, AppUser> byId = users.findAllById(list.stream().map(Membership::getUserId).toList())
            .stream().collect(Collectors.toMap(AppUser::getId, Function.identity()));
        return list.stream()
            .map(m -> new MemberView(m, byId.get(m.getUserId())))
            .sorted(java.util.Comparator.comparing(v -> v.user().getDisplayName().toLowerCase(Locale.ROOT)))
            .toList();
    }

    @Transactional
    public MemberView updateMember(UUID institutionId, UUID membershipId, Set<Role> roles, MembershipStatus status) {
        if (roles.isEmpty()) {
            throw new BadRequestException("roles must not be empty");
        }
        // Serialise concurrent member changes in this institution so the last-admin check cannot race.
        institutions.findByIdForUpdate(institutionId).orElseThrow(() -> new NotFoundException("Institution not found"));
        Membership target = memberships.findByIdAndInstitutionId(membershipId, institutionId)
            .orElseThrow(() -> new NotFoundException("Member not found"));

        boolean remainsActiveAdmin = status == MembershipStatus.ACTIVE && roles.contains(Role.ADMIN);
        if (target.isActiveAdmin() && !remainsActiveAdmin) {
            long otherAdmins = memberships.findByInstitutionId(institutionId).stream()
                .filter(m -> !m.getId().equals(membershipId) && m.isActiveAdmin())
                .count();
            if (otherAdmins == 0) {
                throw new BadRequestException("An institution needs at least one active admin");
            }
        }
        boolean losesAccess = status == MembershipStatus.DISABLED || !roles.containsAll(target.getRoles());
        target.change(roles, status);
        memberships.save(target);
        AppUser user = users.findById(target.getUserId()).orElseThrow();
        if (losesAccess && user.getEmail() != null) {
            // A disabled or demoted member must not be able to restore access through an invitation sent earlier.
            invitations.revokePendingFor(institutionId, AuthService.normalizeEmail(user.getEmail()), clock.instant());
        }
        return new MemberView(target, user);
    }

    private void apply(Institution institution, Draft d) {
        String name = d.name() == null ? "" : d.name().trim();
        if (name.isEmpty()) {
            throw new BadRequestException("name must not be blank");
        }
        if (name.length() > MAX_TEXT) {
            throw new BadRequestException("name must be at most 200 characters");
        }
        InstitutionKind kind;
        try {
            kind = InstitutionKind.valueOf(d.kind() == null ? "" : d.kind().trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("kind must be one of MOSQUE, SCHOOL, OTHER");
        }
        String timezone = d.timezone() == null || d.timezone().isBlank() ? DEFAULT_TIMEZONE : d.timezone().trim();
        try {
            ZoneId.of(timezone);
        } catch (DateTimeException e) {
            throw new BadRequestException("timezone is not a valid time zone id");
        }
        Riwaya riwaya = d.defaultRiwaya() == null || d.defaultRiwaya().isBlank()
            ? Riwaya.WARSH
            : Riwaya.parse(d.defaultRiwaya()).orElseThrow(() -> new BadRequestException("defaultRiwaya is not a known riwaya"));
        int interval = d.revisionIntervalDays() == null ? DEFAULT_REVISION_INTERVAL_DAYS : d.revisionIntervalDays();
        if (interval < 1 || interval > 365) {
            throw new BadRequestException("revisionIntervalDays must be between 1 and 365");
        }
        String city = d.city() == null || d.city().isBlank() ? null : d.city().trim();
        if (city != null && city.length() > MAX_TEXT) {
            throw new BadRequestException("city must be at most 200 characters");
        }
        institution.apply(name, kind, city, timezone, riwaya.name(), interval);
    }
}
