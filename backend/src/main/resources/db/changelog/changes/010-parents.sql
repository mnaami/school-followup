--liquibase formatted sql
--changeset school-followup:010-parents
create table parent_student (
    parent_user_id uuid references app_user (id),
    student_id uuid references student (id),
    institution_id uuid not null references institution (id),
    relation varchar(10) not null check (relation in ('FATHER', 'MOTHER', 'GUARDIAN')),
    created_by uuid not null references app_user (id),
    created_at timestamptz not null,
    primary key (parent_user_id, student_id)
);
create index parent_student_student_idx on parent_student (student_id);

alter table invitation drop constraint invitation_intended_check;
alter table invitation add constraint invitation_intended_check
    check (intended in ('TEACHER', 'ADMIN', 'PARENT'));
alter table invitation add column relation varchar(10) null
    check (relation in ('FATHER', 'MOTHER', 'GUARDIAN'));
-- The relation is set for PARENT invitations and only for them.
alter table invitation add constraint invitation_relation_parent_only
    check ((intended = 'PARENT') = (relation is not null));

create table invitation_student (
    invitation_id uuid references invitation (id) on delete cascade,
    student_id uuid references student (id),
    primary key (invitation_id, student_id)
);
-- The student page lists its pending parent invitations by student.
create index invitation_student_student_idx on invitation_student (student_id);
