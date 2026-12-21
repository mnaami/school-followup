--liquibase formatted sql
--changeset school-followup:014-prayer-settings
-- Prayer hours follow the institution's wilaya (code "01".."69", from geo/wilayas.csv). Corrections are minutes added
-- to the calculated hour. Not part of the institution PUT: an installed older app must not clear them.
alter table institution add column prayer_wilaya varchar(2) check (prayer_wilaya ~ '^[0-9]{2}$');
alter table institution add column prayer_fajr_correction integer not null default 0 check (prayer_fajr_correction between -15 and 15);
alter table institution add column prayer_dhuhr_correction integer not null default 0 check (prayer_dhuhr_correction between -15 and 15);
alter table institution add column prayer_asr_correction integer not null default 0 check (prayer_asr_correction between -15 and 15);
alter table institution add column prayer_maghrib_correction integer not null default 0 check (prayer_maghrib_correction between -15 and 15);
alter table institution add column prayer_isha_correction integer not null default 0 check (prayer_isha_correction between -15 and 15);
