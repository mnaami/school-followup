--liquibase formatted sql
--changeset school-followup:004-tenancy
create table institution (
    id uuid primary key,
    name varchar(200) not null,
    kind varchar(10) not null check (kind in ('MOSQUE', 'SCHOOL', 'OTHER')),
    city varchar(200),
    timezone varchar(64) not null,
    default_riwaya varchar(10) not null references riwaya (code),
    revision_interval_days integer not null check (revision_interval_days between 1 and 365),
    created_by uuid not null references app_user (id),
    created_at timestamptz not null
);

create table membership (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    user_id uuid not null references app_user (id),
    status varchar(10) not null check (status in ('ACTIVE', 'DISABLED')),
    unique (institution_id, user_id)
);
create index membership_user_idx on membership (user_id);

create table membership_role (
    membership_id uuid not null references membership (id) on delete cascade,
    role varchar(10) not null check (role in ('ADMIN', 'TEACHER')),
    primary key (membership_id, role)
);

-- Used by the invitation flow (a later task); created here so tenancy owns one migration.
create table invitation (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    email varchar(320) not null,
    intended varchar(10) not null check (intended in ('TEACHER', 'ADMIN')),
    token_hash varchar(64) not null unique,
    expires_at timestamptz not null,
    accepted_at timestamptz,
    revoked_at timestamptz,
    created_by uuid not null references app_user (id),
    created_at timestamptz not null
);
create index invitation_institution_idx on invitation (institution_id);
