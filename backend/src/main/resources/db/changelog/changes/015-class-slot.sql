--liquibase formatted sql
--changeset school-followup:015-class-slot
-- Weekly class slots. weekday 1..7 = ISO Monday..Sunday. A point is a clock time (whole minutes) or a prayer:
-- exactly one for the start, at most one for the end (no end = open-ended).
create table class_slot (
    id uuid primary key,
    class_id uuid not null references class_group (id) on delete cascade,
    weekday integer not null check (weekday between 1 and 7),
    start_time time,
    start_prayer varchar(10) check (start_prayer in ('FAJR', 'DHUHR', 'ASR', 'MAGHRIB', 'ISHA')),
    end_time time,
    end_prayer varchar(10) check (end_prayer in ('FAJR', 'DHUHR', 'ASR', 'MAGHRIB', 'ISHA')),
    constraint class_slot_start_one check ((start_time is null) <> (start_prayer is null)),
    constraint class_slot_end_at_most_one check (end_time is null or end_prayer is null),
    constraint class_slot_whole_minutes check (
        (start_time is null or extract(second from start_time) = 0)
        and (end_time is null or extract(second from end_time) = 0))
);
create index class_slot_class_idx on class_slot (class_id);
