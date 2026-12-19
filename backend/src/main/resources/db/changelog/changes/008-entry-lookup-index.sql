--liquibase formatted sql
--changeset school-followup:008-entry-lookup-index
create index quran_entry_student_date_idx on quran_entry (student_id, entry_date, recorded_at);
