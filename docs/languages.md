# Languages

Arabic is the default for everyone; English can be chosen on the sign-in screens and in «المزيد». Design: [2026-12-21-multi-language-design.md](superpowers/specs/2026-12-21-multi-language-design.md).

## Changing or adding text

- App: every key goes in both `app/lib/l10n/app_ar.arb` and `app_en.arb`, then run `flutter gen-l10n`. `test/l10n/arb_parity_test.dart` checks the keys, the placeholders, and that no Arabic text sits in Dart code.
- Backend (range labels, ratings, subjects, emails, notifications): `backend/src/main/resources/i18n/messages_<code>.properties`, checked by `MessagesTest`.
- Range labels are written on both sides and share `fixtures/range-format.json`.

## Adding a language

1. `app/lib/l10n/app_<code>.arb` with every key; `languageName` is the language's own name. The pickers list it on their own.
2. `messages_<code>.properties` and a constant in `AppLanguage.java`.
3. An `expected…` column in the range fixture, and the new code in `arb_parity_test.dart`.
4. Surah names use the Latin transliteration in every language but Arabic.

## Visual check (2026-12-21)

Web (phone size) and the Android emulator (API 35, device set to English) against a local backend, as admin/teacher and as parent, in both languages: sign-in, home, classes, class, overview, recording, range picker, student, parents, members, settings, follow-up, notifications, more. Also checked: a restart, a live switch, and an Arabic account signing in after an English one on the same device.
