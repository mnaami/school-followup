--liquibase formatted sql
--changeset school-followup:007-sessions
create table subject (
    id uuid primary key,
    institution_id uuid references institution (id),
    code varchar(40) not null,
    name_ar varchar(100) not null,
    kind varchar(10) not null check (kind in ('QURAN', 'GENERAL')),
    archived boolean not null default false,
    unique (institution_id, code)
);
create unique index subject_builtin_code_uq on subject (code) where institution_id is null;
create index subject_institution_idx on subject (institution_id);

insert into subject (id, institution_id, code, name_ar, kind) values
    ('00000000-0000-7000-8000-000000000001', null, 'QURAN', 'تحفيظ', 'QURAN'),
    ('00000000-0000-7000-8000-000000000002', null, 'LESSON', 'دروس', 'GENERAL'),
    ('00000000-0000-7000-8000-000000000003', null, 'SIRA', 'سيرة', 'GENERAL');

create table rating_scale_level (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    rank integer not null check (rank between 1 and 10),
    label_ar varchar(100) not null,
    counts_as_memorized boolean not null,
    flags_revision boolean not null,
    color varchar(7) not null check (color ~ '^#[0-9A-Fa-f]{6}$'),
    archived boolean not null default false
);
create index rating_scale_level_institution_idx on rating_scale_level (institution_id);
create unique index rating_scale_level_active_rank_uq on rating_scale_level (institution_id, rank) where not archived;

insert into rating_scale_level (id, institution_id, rank, label_ar, counts_as_memorized, flags_revision, color)
select gen_random_uuid(), i.id, d.rank, d.label_ar, d.counts_as_memorized, d.flags_revision, d.color
from institution i
cross join (values
    (5, 'ممتاز', true, false, '#2E7D32'),
    (4, 'جيد', true, false, '#558B2F'),
    (3, 'متوسط', true, false, '#F9A825'),
    (2, 'ضعيف', true, true, '#EF6C00'),
    (1, 'لم يحفظ', false, false, '#C62828')
) as d (rank, label_ar, counts_as_memorized, flags_revision, color);

create table session (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    class_id uuid not null references class_group (id),
    subject_id uuid not null references subject (id),
    teacher_id uuid not null references app_user (id),
    date date not null,
    note text,
    created_at timestamptz not null,
    updated_at timestamptz not null
);
create index session_institution_class_date_idx on session (institution_id, class_id, date);

create table session_student (
    session_id uuid not null references session (id) on delete cascade,
    student_id uuid not null references student (id),
    attendance varchar(10) not null check (attendance in ('PRESENT', 'ABSENT', 'LATE', 'EXCUSED')),
    teacher_note text,
    private_note text,
    primary key (session_id, student_id)
);
create index session_student_student_idx on session_student (student_id);

create table quran_entry (
    id uuid primary key,
    institution_id uuid not null references institution (id),
    student_id uuid not null references student (id),
    session_id uuid references session (id) on delete cascade,
    kind varchar(10) not null check (kind in ('NEW', 'REVISION', 'BASELINE')),
    riwaya varchar(10) not null references riwaya (code),
    from_idx integer not null,
    to_idx integer not null,
    rating_level_id uuid references rating_scale_level (id),
    entry_date date not null,
    mistakes_note text,
    private_note text,
    recorded_by uuid not null references app_user (id),
    recorded_at timestamptz not null,
    check (from_idx between 1 and to_idx),
    check ((kind = 'BASELINE' and session_id is null and rating_level_id is null)
        or (kind <> 'BASELINE' and session_id is not null and rating_level_id is not null))
);
create index quran_entry_student_idx on quran_entry (student_id);
create index quran_entry_session_idx on quran_entry (session_id);

create table student_quran_segment (
    id uuid primary key,
    student_id uuid not null references student (id),
    riwaya varchar(10) not null references riwaya (code),
    from_idx integer not null,
    to_idx integer not null,
    memorized_on date not null,
    last_revised_on date,
    last_rating_level_id uuid references rating_scale_level (id),
    last_flags_revision boolean not null default false,
    last_entry_id uuid,
    check (from_idx between 1 and to_idx)
);
create index student_quran_segment_student_idx on student_quran_segment (student_id);
