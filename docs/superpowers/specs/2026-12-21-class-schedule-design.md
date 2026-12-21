# Class schedule (مواعيد الحلقة) — design

Status: draft, waiting for approval.

## Why

A حلقة has no schedule today: the app only knows the sessions already recorded. Mosques plan around prayers as often as around the clock («الأحد من 18:00 إلى 19:00», «الأحد من بعد المغرب إلى العشاء»). With a schedule, a teacher sees what is on today, and a parent sees when the next class is.

## What people see

**Class page**, a card under the averages, visible to everyone who can open the class:

```
مواعيد الحلقة                      تعديل
الأحد      من بعد المغرب إلى العشاء   17:35 – 19:03
الثلاثاء   من 18:00 إلى 19:00
الجمعة     بعد الفجر                 06:23
```

- The hours beside a prayer slot are those of its next occurrence, so they move through the year. Without a location only the names show, and the class's teacher and the admins see «حدِّد الولاية لعرض أوقات الصلاة».
- No schedule: an admin sees «لم تُحدَّد المواعيد» with «إضافة»; others see no card.
- «تعديل» (admins only) opens a sheet listing the slots. Each has a day, a start and an optional end. Start and end are each a prayer or a clock time. Slots can be added and removed, and one save stores the whole list.

**Teacher home**, «حلقاتي»: today's classes first, in time order, then the others.

| Class | Second line | Pill |
|---|---|---|
| on today, not recorded | «اليوم بعد المغرب (17:35) إلى العشاء» | «لم تُسجَّل اليوم» (warning) |
| recorded today | as above, or as now if not on today | «تمّ اليوم» |
| has a schedule, not on today | next slot, «الثلاثاء 18:00» | none |
| no schedule | as now | as now |

The «حصص مسجّلة اليوم» card counts recorded classes out of those expected today: on today, without a schedule, or recorded anyway. If none is expected, it shows «لا حلقات اليوم».

**Parent home**, on each child's card: «الحلقة القادمة: الأحد بعد المغرب (17:35)». Today's slot stays until the end of the day. No line without a schedule.

## Rules

- **Prayers:** Fajr, Dhuhr, Asr, Maghrib, Isha. A start reads «بعد المغرب», an end reads «إلى العشاء». The calculated hour is shown beside the name. It is the time the prayer begins, not when the congregation finishes.
- **Calculation:** on the server, offline, with the `adhan` library and the Algerian angles (Fajr 18°, Isha 17°), Asr with shadow length 1. Whole minutes, in the institution's time zone. Example for 21 December 2026 with these angles: Algiers Maghrib 17:35, Oran 17:53, so the place matters.
- **Place:** the teacher's own address (the user's decision). Each teacher picks their wilaya once in «المزيد», from a built-in list with coordinates. Only the wilaya is stored, never a street, and only the teacher sees it; others see just the hours.
- **Which teacher:** with one teacher, theirs. With several, theirs if all who set one share the same wilaya. If they differ, or none has set one, the institution's wilaya (set by an admin in the settings) is used. If that is missing too, only prayer names show. The existing free-text `city` stays as it is.
- **Correction:** an admin can shift each prayer by up to 15 minutes either way, to match the mosque's own timetable. It applies only when the wilaya used is the institution's own.
- **Order within a day:** by the calculated hour. Without a place, fixed hours that are never shown (Fajr 05:00, Dhuhr 12:30, Asr 15:45, Maghrib 18:45, Isha 20:15) do the sorting.
- **Validation:** two clock times or two prayers must go forward. A mix is not checked, because the prayer's hour changes through the year. An exact duplicate is refused. At most 14 slots per class. A slot never crosses midnight.
- **Today** is the institution's date, from its time zone, as elsewhere.
- **Permissions:** admins of the institution edit, like the class name and teachers. An archived class cannot be edited.
- **Recording is unchanged:** a session can be recorded on any day, with or without a slot. Attendance, follow-up and stale-class rules do not use the schedule.
- Days are listed from Sunday to Saturday. Clock times are 24-hour and direction-isolated.

## Data and API

- New table `class_slot`: class, weekday (1–7), and for the start and the end either a time or a prayer; start is required, end optional. Database checks enforce "exactly one" and "at most one".
- `app_user` gets an optional wilaya code, which only its owner can read and change; `institution` gets an optional wilaya code and five minute corrections. The wilaya list is reference data shipped with the server.
- `PUT /api/v1/institutions/{iid}/classes/{cid}/schedule` replaces the list. It is separate from the class update, so an older app that saves a class name cannot erase the schedule.
- Added to responses: the schedule on the class; today's slots and the next slot on the teacher home's classes; the next slot on the parent card. The server sends days, times, prayer codes and the calculated hours, and the app writes the words, so Arabic and English both work.
- The change is additive: the installed 0.2.0 app must keep working against the new server, and this is checked.

## Not included

Reminders, cancelling or moving one class, congregation (iqama) times, places outside Algeria, seasonal schedules (Ramadan, summer: the admin edits the slots), rooms, and warnings about a teacher booked twice.

## Approaches

1. **Prayer names plus hours calculated on the server (chosen: the user asked for calculated times).** One calculation for every screen, no outside service. Needs a place.
2. **Prayer names only.** Needs no place, but people must know the hour themselves. Remains the fallback when no wilaya is set.
3. **An outside prayer-times service.** No calculation to maintain, but the app would depend on it and send it locations.

## Order of work

Build after `feat/multi-language` is merged: both change the same app screens and text files, and the new strings then go into Arabic and English together.

## Done when

- An admin can set, change and clear a schedule; teachers and parents see it as above.
- Another institution's class, a teacher and a parent all get refused on edit.
- Tests cover: today across time zones, ordering of mixed slots, calculated hours against the official published timetable for several wilayas and seasons, one teacher, several teachers who agree and who differ, falling back to the institution, no wilaya set, a teacher's wilaya never sent to anyone else, two slots on one day, the next slot wrapping over the week, and a class without a schedule behaving exactly as now.
- `./gradlew check`, `flutter analyze`, `flutter test` and client drift pass, and the three screens are checked on web and emulator.
