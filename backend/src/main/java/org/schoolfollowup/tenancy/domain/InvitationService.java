package org.schoolfollowup.tenancy.domain;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.EnumSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.domain.AuthService;
import org.schoolfollowup.auth.domain.TokenHasher;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.ConflictException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.common.infra.MailDispatcher;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.schoolfollowup.tenancy.infra.InvitationRepository;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class InvitationService {

    static final Duration VALIDITY = Duration.ofDays(7);
    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    private static final int MAX_EMAIL = 320;
    private static final String NOT_FOUND = "Invitation not found";

    public record Preview(String institutionName, Role role, String email) {}

    private final InvitationRepository invitations;
    private final InstitutionRepository institutions;
    private final MembershipRepository memberships;
    private final AppUserRepository users;
    private final MailDispatcher mail;
    private final InvitationEmails emails;
    private final Clock clock;

    public InvitationService(InvitationRepository invitations, InstitutionRepository institutions,
                             MembershipRepository memberships, AppUserRepository users, MailDispatcher mail,
                             InvitationEmails emails, Clock clock) {
        this.invitations = invitations;
        this.institutions = institutions;
        this.memberships = memberships;
        this.users = users;
        this.mail = mail;
        this.emails = emails;
        this.clock = clock;
    }

    @Transactional
    public Invitation invite(UUID institutionId, UUID invitedBy, String rawEmail, String rawRole) {
        String email = parseEmail(rawEmail);
        Role role = parseRole(rawRole);
        Institution institution = institutions.findById(institutionId)
            .orElseThrow(() -> new NotFoundException("Institution not found"));

        users.findByEmail(email)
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
        var content = emails.invitation(institution.getName(), role, token);
        mail.sendAfterCommit(email, content.subject(), content.body());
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
        Invitation invitation = pendingByToken(token);
        String name = institutions.findById(invitation.getInstitutionId()).orElseThrow().getName();
        return new Preview(name, invitation.getRole(), invitation.getEmail());
    }

    /** Accepts the invitation for the caller and returns the institution ID. */
    @Transactional
    public UUID accept(String token, UUID callerId) {
        Invitation invitation = pendingByToken(token);
        AppUser user = users.findById(callerId).orElseThrow();
        if (user.getEmail() == null || !AuthService.normalizeEmail(user.getEmail()).equals(invitation.getEmail())) {
            throw new AccessDeniedException("This invitation was sent to another email address");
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
            roles.add(invitation.getRole());
            m.change(roles, MembershipStatus.ACTIVE);
            memberships.save(m);
        } else {
            memberships.save(new Membership(institutionId, callerId, Set.of(invitation.getRole())));
        }
        if (!user.isEmailVerified()) {
            user.setEmailVerified(true);
            users.save(user);
        }
        return institutionId;
    }

    private Invitation pendingByToken(String token) {
        return invitations.findPendingByTokenHash(TokenHasher.hash(token), clock.instant())
            .orElseThrow(() -> new NotFoundException(NOT_FOUND));
    }

    private static String parseEmail(String raw) {
        String email = raw == null ? "" : AuthService.normalizeEmail(raw);
        if (email.isEmpty() || email.length() > MAX_EMAIL || !EMAIL.matcher(email).matches()) {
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
