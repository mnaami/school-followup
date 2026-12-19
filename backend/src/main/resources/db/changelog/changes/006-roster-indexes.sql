--liquibase formatted sql
--changeset school-followup:006-roster-indexes
create index class_teacher_user_idx on class_teacher (user_id);
create index enrollment_student_idx on enrollment (student_id);
