--liquibase formatted sql
--changeset school-followup:001-quran-reference
create table riwaya (
    code varchar(10) primary key,
    name_ar text not null,
    ayah_count int not null,
    small_division varchar(10) not null
);

create table surah (
    number smallint primary key check (number between 1 and 114),
    name_ar text not null,
    name_latin text not null,
    revelation varchar(6) not null
);

create table riwaya_surah (
    riwaya varchar(10) not null references riwaya (code),
    surah_no smallint not null references surah (number),
    ayah_count smallint not null,
    first_idx int not null,
    last_idx int not null,
    primary key (riwaya, surah_no)
);

create table ayah (
    riwaya varchar(10) not null references riwaya (code),
    idx int not null,
    surah_no smallint not null references surah (number),
    ayah_no smallint not null,
    weight double precision not null,
    primary key (riwaya, idx),
    unique (riwaya, surah_no, ayah_no)
);

create table division (
    riwaya varchar(10) not null references riwaya (code),
    kind varchar(10) not null,
    number smallint not null,
    start_idx int not null,
    end_idx int not null,
    primary key (riwaya, kind, number)
);

insert into riwaya (code, name_ar, ayah_count, small_division) values
    ('WARSH', 'ورش عن نافع', 6214, 'THUMN'),
    ('HAFS', 'حفص عن عاصم', 6236, 'RUB');
