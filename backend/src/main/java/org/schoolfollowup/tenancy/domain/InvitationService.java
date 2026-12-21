package org.schoolfollowup.tenancy.domain;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.EnumSet;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.domain.AuthService;
import org.schoolfollowup.auth.domain.ParentClaimable;
import org.schoolfollowup.auth.domain.TokenHasher;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.common.domain.EmailFormat;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.infra.MailBucket;
import org.schoolfollowup.common.infra.MailDispatcher;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.schoolfollowup.tenancy.infra.InvitationRepository;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class InvitationService {

    /** How long an emailed invitation link (staff or parent) stays usable. */
    public static final Duration VALIDITY = Duration.ofDays(7);
    private static final String NOT_FOUND = "Invitation not found";

    /** {@code role} is null for a PARENT invitation. */
    public record Preview(InvitationAudience kind, Role role, String institutionName, String email) {}

    public record Accepted(InvitationAudience kind, UUID institutionId) {}

    private final InvitationRepository invitations;
    private final InstitutionRepository institutions;
    private final MembershipRepository memberships;
    private final AppUserRepository users;
    private final MailDispatcher mail;
    private final InvitationEmails emails;
    private final ParentInvitationHandler parentInvitations;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public InvitationService(InvitationRepository invitations, InstitutionRepository institutions,
                             MembershipRepository memberships, AppUserRepository users, MailDispatcher mail,
                             InvitationEmails emails, ParentInvitationHandler parentInvitations,
                             ApplicationEventPublisher events, Clock clock) {
        this.invitations = invitations;
        this.institutions = institutions;
        this.memberships = memberships;
        this.users = users;
        this.mail = mail;
        this.emails = emails;
        this.parentInvitations = parentInvitations;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public Invitation invite(UUID institutionId, UUID invitedBy, String rawEmail, String rawRole) {
        String email = parseEmail(rawEmail);
        Role role = parseRole(rawRole);
        Institution institution = institutions.findById(institutionId)
            .orElseThrow(() -> new NotFoundException("Institution not found"));

        Optional<AppUser> invited = users.findByEmail(email);
        invited
            .flatMap(u -> memberships.findByInstitutionIdAndUserId(institutionId, u.getId()))
            .filter(m -> m.getStatus() == MembershipStatus.ACTIVE && m.getRoles().contains(role))
            .ifPresent(m -> {
                throw new ConflictException("Already a member with this role");
            });

        Instant now = clock.instant();
        invitations.revokePendingFor(institutionId, email, now);
        String token = TokenHasher.newToken();
        Invitation invitation = invitations.save(new Invitation(institutionId, email, role,
            TokenHasher.hash(token), now.plus(VALIDITY), invitedBy, now));
        var content = emails.invitation(invited.map(AppUser::getLanguage).orElse(AppLanguage.DEFAULT),
            institution.getName(), role, token);
        mail.sendAfterCommit(MailBucket.STAFF, email, content.subject(), content.body());
        return invitation;
    }

    @Transactional(readOnly = true)
    public List<Invitation> pending(UUID institutionId) {
        return invitations.findPending(institutionId, clock.instant());
    }

    @Transactional
    public void revoke(UUID institutionId, UUID invitationId) {
        if (invitations.revoke(invitationId, institutionId, clock.instant()) != 1) {
            throw new NotFoundException(NOT_FOUND);
        }
    }

    @Transactional(readOnly = true)
    public Preview preview(String token) {
        Invitation invitation = invitations.findPendingByTokenHash(TokenHasher.hash(token), clock.instant())
            .orElseThrow(() -> new NotFoundException(NOT_FOUND));
        String name = institutions.findById(invitation.getInstitutionId()).orElseThrow().getName();
        return new Preview(InvitationAudience.of(invitation.getKind()), invitation.getRole(), name,
            invitation.getEmail());
    }

    /**
     * Accepts the invitation for the caller, who must own its email. A staff invitation grants its role; a PARENT
     * one links the caller to its students and never creates a membership. Either way the email is now verified,
     * so any other pending parent invitations for it are claimed too.
     */
    @Transactional
    public Accepted accept(String token, UUID callerId) {
        String hash = TokenHasher.hash(token);
        Instant now = clock.instant();
        InvitationKind kind = invitations.findPendingKind(hash, now).orElseThrow(() -> new NotFoundException(NOT_FOUND));
        AppUser user = users.findById(callerId).orElseThrow();
        Invitation invitation;
        if (kind == InvitationKind.PARENT) {
            invitation = invitations.lockPendingParent(hash, now).orElseThrow(() -> new NotFoundException(NOT_FOUND));
            requireAddressedTo(invitation, user);
            parentInvitations.acceptByToken(invitation, callerId);
        } else {
            invitation = invitations.findPendingByTokenHash(hash, now)
                .orElseThrow(() -> new NotFoundException(NOT_FOUND));
            requireAddressedTo(invitation, user);
            acceptStaff(invitation, callerId);
        }
        if (!user.isEmailVerified()) {
            user.setEmailVerified(true);
            users.save(user);
        }
        events.publishEvent(new ParentClaimable(callerId, invitation.getEmail()));
        return new Accepted(InvitationAudience.of(kind), invitation.getInstitutionId());
    }

    private static void requireAddressedTo(Invitation invitation, AppUser user) {
        if (user.getEmail() == null || !AuthService.normalizeEmail(user.getEmail()).equals(invitation.getEmail())) {
            throw new AccessDeniedException("This invitation was sent to another email address");
        }
    }

    private void acceptStaff(Invitation invitation, UUID callerId) {
        Role role = invitation.getRole();
        if (role == null) {
            // Only staff kinds reach here; never create a membership without a role.
            throw new NotFoundException(NOT_FOUND);
        }
        UUID institutionId = invitation.getInstitutionId();
        // Same lock as InstitutionService.updateMember: a concurrent disable cannot interleave with this accept.
        institutions.findByIdForUpdate(institutionId).orElseThrow(() -> new NotFoundException(NOT_FOUND));
        if (invitations.consume(invitation.getId(), clock.instant()) != 1) {
            throw new NotFoundException(NOT_FOUND);
        }
        var existing = memberships.findByInstitutionIdAndUserId(institutionId, callerId);
        if (existing.isPresent()) {
            Membership m = existing.get();
            Set<Role> roles = EnumSet.noneOf(Role.class);
            // A disabled member comes back with exactly the invited role; an active one keeps theirs.
            if (m.getStatus() == MembershipStatus.ACTIVE) {
                roles.addAll(m.getRoles());
            }
            roles.add(role);
            m.change(roles, MembershipStatus.ACTIVE);
            memberships.save(m);
        } else {
            memberships.save(new Membership(institutionId, callerId, Set.of(role)));
        }
    }

    private static String parseEmail(String raw) {
        String email = raw == null ? "" : AuthService.normalizeEmail(raw);
        if (!EmailFormat.isValid(email)) {
            throw new BadRequestException("email is not a valid address");
        }
        return email;
    }

    private static Role parseRole(String raw) {
        try {
            return Role.valueOf(raw == null ? "" : raw.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("role must be TEACHER or ADMIN");
        }
    }
}
