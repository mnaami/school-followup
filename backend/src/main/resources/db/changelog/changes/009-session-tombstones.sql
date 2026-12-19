--liquibase formatted sql
--changeset school-followup:009-session-tombstones
create table deleted_session (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    deleted_at timestamptz not null
);
create index deleted_session_institution_idx on deleted_session (institution_id);
