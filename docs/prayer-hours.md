# Prayer hours

Prayer hours are calculated on the server (`schedule/domain/PrayerHours`) from the institution's wilaya, with the
`com.batoulapps.adhan:adhan:1.2.1` library (Fajr 18°, Isha 17°, Asr shadow factor 1), as whole minutes in the
institution's time zone. Each institution can add a correction of −15..15 minutes per prayer.

**Maghrib** is calculated sunset plus a fixed `MAGHRIB_OFFSET_MINUTES` (4). The raw value was 3–4 minutes earlier than
the Ministry's announced times for 2026-02-19. The check is `PrayerHoursTest` against
`backend/src/test/resources/fixtures/prayer-hours.csv` (Fajr and Maghrib for six wilayas, within 2 minutes). Dhuhr,
Asr, Isha and other seasons are not yet compared with an official timetable.

## Wilaya list

`backend/src/main/resources/geo/wilayas.csv` (`code,name_ar,name_latin,lat,lon`; 69 rows, code as two digits) comes from
the `geoalgeria` npm package, version 2.7.0, `data/csv/wilayas.csv` (`name_fr` is stored as `name_latin`; the other
columns were dropped). Wilaya 16 reads «Algiers», not «Alger», since English is the other app language; the app
still finds it by «Alger» through a small alias in `wilaya_picker.dart`.

- Source: <https://www.npmjs.com/package/geoalgeria>, licence MIT.
- The coordinates of wilayas 7, 16, 25, 32, 52 and 61 derive from OpenStreetMap data under the ODbL:
  © OpenStreetMap contributors.
