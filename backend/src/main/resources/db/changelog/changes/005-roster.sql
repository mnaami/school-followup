--liquibase formatted sql
--changeset school-followup:005-roster
create table class_group (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    name varchar(200) not null,
    subject_hint varchar(200),
    archived boolean not null default false
);
create index class_group_institution_idx on class_group (institution_id);
create unique index class_group_active_name_uq on class_group (institution_id, lower(name)) where not archived;

create table class_teacher (
    class_id uuid not null references class_group (id) on delete cascade,
    user_id uuid not null references app_user (id),
    primary key (class_id, user_id)
);

create table student (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    first_name varchar(200) not null,
    last_name varchar(200) not null,
    gender varchar(10) not null check (gender in ('MALE', 'FEMALE')),
    birth_date date,
    riwaya varchar(10) references riwaya (code),
    direction varchar(10) not null default 'BACKWARD' check (direction in ('BACKWARD', 'FORWARD')),
    tracking_unit varchar(10) not null default 'SMALL' check (tracking_unit in ('SURAH', 'JUZ', 'HIZB', 'SMALL', 'CUSTOM')),
    target_from_idx integer,
    target_to_idx integer,
    active boolean not null default true,
    created_at timestamptz not null,
    check ((target_from_idx is null and target_to_idx is null)
        or (target_from_idx is not null and target_to_idx is not null and target_from_idx <= target_to_idx))
);
create index student_institution_idx on student (institution_id);

create table enrollment (
    id uuid primary key,
    student_id uuid not null references student (id),
    class_id uuid not null references class_group (id),
    start_date date not null,
    end_date date,
    check (end_date is null or end_date >= start_date)
);
create unique index enrollment_open_student_uq on enrollment (student_id) where end_date is null;
create index enrollment_open_class_idx on enrollment (class_id) where end_date is null;
