package org.schoolfollowup.tenancy.domain;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Table;
import java.util.EnumSet;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "membership")
public class Membership {

    @Id
    private UUID id;

    @Column(name = "institution_id", nullable = false)
    private UUID institutionId;

    @Column(name = "user_id", nullable = false)
    private UUID userId;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "membership_role", joinColumns = @JoinColumn(name = "membership_id"))
    @Enumerated(EnumType.STRING)
    @Column(name = "role", nullable = false)
    private Set<Role> roles = EnumSet.noneOf(Role.class);

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private MembershipStatus status = MembershipStatus.ACTIVE;

    protected Membership() {}

    public Membership(UUID institutionId, UUID userId, Set<Role> roles) {
        this.id = UuidV7.next();
        this.institutionId = institutionId;
        this.userId = userId;
        this.roles = EnumSet.copyOf(roles);
    }

    public void change(Set<Role> newRoles, MembershipStatus newStatus) {
        this.roles.clear();
        this.roles.addAll(newRoles);
        this.status = newStatus;
    }

    public boolean isActiveAdmin() {
        return status == MembershipStatus.ACTIVE && roles.contains(Role.ADMIN);
    }

    public UUID getId() { return id; }
    public UUID getInstitutionId() { return institutionId; }
    public UUID getUserId() { return userId; }
    public Set<Role> getRoles() { return Set.copyOf(roles); }
    public MembershipStatus getStatus() { return status; }
}
