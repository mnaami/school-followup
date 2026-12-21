# Multi-language Implementation Plan

> **For agentic workers:** use superpowers:executing-plans. Steps use checkboxes.

**Goal:** Arabic default, English selectable, app + server text.
**Architecture:** server reads `Accept-Language` for responses, `app_user.locale` for mail/push. App holds language in a Riverpod notifier (prefs + account sync).
**Spec:** [design](../specs/2026-12-21-multi-language-design.md)

## Constraints

Arabic wording unchanged. «حلقة» only. No secrets. No push/PR without OK. Local backend on 8090.

## Review focus

- Shared tablet: A's unsynced choice must not reach B.
- `fr` or broken `Accept-Language` → Arabic, never an error.
- User text containing `{0}` in a mail → printed as is.
- Renamed rating → shown as typed in English.
- Two parents, two languages, one session → each their own text.

## Tasks

### 1. Server texts
- [ ] `common/i18n`: `AppLanguage {AR, EN}` (`of(tag)`, `supported(tag)`), `Messages.get(lang, key, args…)`, `RequestLanguage.current()`; `i18n/messages_{ar,en}.properties`
- [ ] Tests: same keys, same placeholders, no re-substitution, header parsing
- [ ] `RangeFormatter.format(q, unit, range, lang)`; `expectedEn` on every row of `fixtures/range-format.json`
- [ ] Built-in rating and subject display names; new response fields `RatingLevelResponse.label`, `SubjectResponse.name`; raw `labelAr`, `nameAr` stay

### 2. Server account locale
- [ ] `MeDto.locale`, `PUT /me/locale` (204; unsupported 400); register and Google sign-up take the request language
- [ ] Emails and notifications in recipient's locale; mixed-parents test
- [ ] Export contract, regenerate client, `./gradlew check`

### 3. App language state
- [ ] `core/l10n/app_language.dart`: `AppLanguage` list, `AppLanguageController.choose/adopt`, account sync, header on every request
- [ ] Label-carrying providers watch the language
- [ ] More row, login/register switch, `<html lang dir>`, Google button
- [ ] Tests: default ar on en device, restart, offline pending, shared device, refetch

### 4. English text and layout
- [ ] `app_en.arb`; test same keys + placeholders + no Arabic in en
- [ ] Dart `RangeFormatter` + picker from ARB; Latin names in UI font
- [ ] LTR test of main screens; overflow check at phone width

### 5. Verify
- [ ] `./gradlew check`, `flutter analyze`, `flutter test`
- [ ] Fresh reviewer on whole branch
- [ ] Walk web + AVD `M7_Walkthrough`, both languages
- [ ] Ask before push/PR

## Unresolved questions

None blocking. English app name "Hifz Follow-up" can change until release.
