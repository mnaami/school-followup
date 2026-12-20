--liquibase formatted sql
--changeset school-followup:013-refresh-grace
-- Set only by rotation (never by logout or revoke-all): a token replaced at most 60 s ago may be replayed once more.
alter table refresh_token add column replaced_at timestamptz;
alter table refresh_token add column replaced_by_id uuid references refresh_token (id) on delete set null;
