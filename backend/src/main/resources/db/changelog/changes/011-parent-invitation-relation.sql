--liquibase formatted sql
--changeset school-followup:011-parent-invitation-relation
-- Each pending child of a PARENT invitation keeps its own relation; accepting gives each link its own.
alter table invitation_student add column relation varchar(10) null;
update invitation_student s set relation = i.relation from invitation i where i.id = s.invitation_id;
alter table invitation_student alter column relation set not null;
alter table invitation_student add constraint invitation_student_relation_check
    check (relation in ('FATHER', 'MOTHER', 'GUARDIAN'));

alter table invitation drop constraint invitation_relation_parent_only;
alter table invitation drop constraint if exists invitation_relation_check;
alter table invitation drop column relation;
