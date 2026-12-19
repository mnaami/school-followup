--liquibase formatted sql
--changeset school-followup:003-identity
create table app_user (
    id uuid primary key,
    email varchar(320) unique,
    email_verified boolean not null default false,
    password_hash varchar(255),
    google_sub varchar(255) unique,
    display_name varchar(200) not null,
    phone varchar(50),
    locale varchar(10) not null default 'ar',
    platform_admin boolean not null default false,
    created_at timestamptz not null
);

create table refresh_token (
    id uuid primary key,
    user_id uuid not null references app_user (id) on delete cascade,
    token_hash varchar(64) not null unique,
    expires_at timestamptz not null,
    revoked_at timestamptz,
    device_label varchar(200),
    created_at timestamptz not null
);
create index refresh_token_user_idx on refresh_token (user_id);

create table user_token (
    id uuid primary key,
    user_id uuid not null references app_user (id) on delete cascade,
    purpose varchar(20) not null check (purpose in ('VERIFY_EMAIL', 'RESET_PASSWORD')),
    token_hash varchar(64) not null unique,
    expires_at timestamptz not null,
    used_at timestamptz,
    created_at timestamptz not null
);
create index user_token_user_idx on user_token (user_id);
