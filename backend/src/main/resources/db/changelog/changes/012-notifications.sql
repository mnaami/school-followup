--liquibase formatted sql
--changeset school-followup:012-notifications
-- One row per (parent, session, student): a re-saved session never notifies twice.
create table notification (
    id uuid primary key,
    user_id uuid not null references app_user (id),
    type varchar(20) not null check (type in ('SESSION_RECORDED', 'ABSENT')),
    student_id uuid not null references student (id),
    session_id uuid not null,
    institution_id uuid not null,
    title_ar varchar(200) not null,
    body_ar varchar(500) not null,
    read_at timestamptz,
    created_at timestamptz not null,
    unique (user_id, session_id, student_id)
);
create index notification_user_created_idx on notification (user_id, created_at desc);

-- A token belongs to the last user who registered it on that device.
create table device_token (
    id uuid primary key,
    user_id uuid not null references app_user (id),
    platform varchar(10) not null check (platform in ('ANDROID', 'WEB', 'MACOS')),
    token varchar(4096) not null unique,
    last_seen_at timestamptz not null
);
create index device_token_user_idx on device_token (user_id);
