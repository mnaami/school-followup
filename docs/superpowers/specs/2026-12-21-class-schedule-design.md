# Class schedule (مواعيد الحلقة) — design

Status: draft, waiting for approval.

## Why

A حلقة has no schedule today: the app only knows the sessions already recorded. Mosques plan around prayers as often as around the clock («الأحد من 18:00 إلى 19:00», «الأحد من بعد المغرب إلى العشاء»). With a schedule, a teacher sees what is on today, and a parent sees when the next class is.

## What people see

**Class page**, a card under the averages, visible to everyone who can open the class:

```
مواعيد الحلقة                      تعديل
الأحد      من بعد المغرب إلى العشاء
الثلاثاء   من 18:00 إلى 19:00
الجمعة     بعد الفجر
```

- No schedule: an admin sees «لم تُحدَّد المواعيد» with «إضافة»; others see no card.
- «تعديل» (admins only) opens a sheet listing the slots. Each has a day, a start and an optional end. Start and end are each a prayer or a clock time. Slots can be added and removed, and one save stores the whole list.

**Teacher home**, «حلقاتي»: today's classes first, in time order, then the others.

| Class | Second line | Pill |
|---|---|---|
| on today, not recorded | «اليوم بعد المغرب إلى العشاء» | «لم تُسجَّل اليوم» (warning) |
| recorded today | as above, or as now if not on today | «تمّ اليوم» |
| has a schedule, not on today | next slot, «الثلاثاء 18:00» | none |
| no schedule | as now | as now |

The «حصص مسجّلة اليوم» card counts recorded classes out of those expected today: on today, without a schedule, or recorded anyway. If none is expected, it shows «لا حلقات اليوم».

**Parent home**, on each child's card: «الحلقة القادمة: الأحد بعد المغرب». Today's slot stays until the end of the day. No line without a schedule.

## Rules

- **Prayers:** Fajr, Dhuhr, Asr, Maghrib, Isha. A start reads «بعد المغرب», an end reads «إلى العشاء». Only names are shown, never a calculated hour.
- **Order within a day:** fixed nominal hours (Fajr 05:00, Dhuhr 12:30, Asr 15:45, Maghrib 18:45, Isha 20:15) sort prayer and clock slots together. They are used only for sorting and never shown.
- **Validation:** two clock times or two prayers must go forward. A mix is not checked, because the real hour is unknown. An exact duplicate is refused. At most 14 slots per class. A slot never crosses midnight.
- **Today** is the institution's date, from its time zone, as elsewhere.
- **Permissions:** admins of the institution edit, like the class name and teachers. An archived class cannot be edited.
- **Recording is unchanged:** a session can be recorded on any day, with or without a slot. Attendance, follow-up and stale-class rules do not use the schedule.
- Days are listed from Sunday to Saturday. Clock times are 24-hour and direction-isolated.

## Data and API

- New table `class_slot`: class, weekday (1–7), and for the start and the end either a time or a prayer; start is required, end optional. Database checks enforce "exactly one" and "at most one".
- `PUT /api/v1/institutions/{iid}/classes/{cid}/schedule` replaces the list. It is separate from the class update, so an older app that saves a class name cannot erase the schedule.
- Added to responses: the schedule on the class; today's slots and the next slot on the teacher home's classes; the next slot on the parent card. The server sends days, times and prayer codes, and the app writes the words, so Arabic and English both work.
- The change is additive: the installed 0.2.0 app must keep working against the new server, and this is checked.

## Not included

Reminders, cancelling or moving one class, calculated prayer hours, seasonal schedules (Ramadan, summer: the admin edits the slots), rooms, and warnings about a teacher booked twice.

## Approaches

1. **Prayer names, no calculation (recommended, and what this design builds).** Always correct, needs no location. Exact-time reminders are not possible for prayer slots.
2. **Calculated prayer hours.** Also shows the hour each day. Needs each mosque's city as coordinates and a method matching the official Algerian times; a wrong minute would cost trust. It can be added on top of 1 without changing stored slots.
3. **One free-text line.** Cheapest, but the homes could not know what is on today.

## Order of work

Build after `feat/multi-language` is merged: both change the same app screens and text files, and the new strings then go into Arabic and English together.

## Done when

- An admin can set, change and clear a schedule; teachers and parents see it as above.
- Another institution's class, a teacher and a parent all get refused on edit.
- Tests cover: today across time zones, ordering of mixed slots, two slots on one day, the next slot wrapping over the week, and a class without a schedule behaving exactly as now.
- `./gradlew check`, `flutter analyze`, `flutter test` and client drift pass, and the three screens are checked on web and emulator.
