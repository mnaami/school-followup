# Multi-language support: English next to Arabic

Approved 2026-12-21.

**Intent.** Arabic stays the default for everyone. English is a second language a user can choose. A third language must need no restructuring.

**Not in scope.** Other languages, following the device language, editing translations of institution data.

## Decisions

1. **Choosing.** A language row in «المزيد» and a switch on the login and register screens. Kept on the device, saved to `app_user.locale`; a change made offline is saved later.
2. **Signing in.** The account's language applies, unless the user picked one while signed out: that pick is saved to the account. A pending change belongs to the user who made it and never reaches another account on a shared device.
3. **Default.** Always Arabic, whatever the device language, until changed.
4. **Server text.** The app sends `X-App-Language` (not `Accept-Language`, which browsers fill in themselves); the server writes range labels, built-in ratings and built-in subjects in it. No header or an unsupported language means Arabic. Switching refetches the data that carries labels.
5. **Emails, notifications, push.** Recipient's saved language; Arabic without an account. New accounts start with the language of the sign-up request. Stored notifications keep their language.
6. **Adding a language.** One ARB, one `i18n/messages_<code>.properties`, one entry in each language list.

## English mode

| Item | Shown as |
|---|---|
| Surah names | Latin names from the reference data |
| Riwaya, units | Warsh, Hafs, Hizb, Juz, Thumn, Rub |
| Built-in ratings and subjects | Translated while unchanged; the stored Arabic is not touched |
| Institution-written names, people, notes | As typed |
| Quran text | Arabic |
| حلقة | Class |
| App name in the app | Hifz Follow-up |
| Launcher icon name, web manifest, web splash | Arabic |

Arabic wording is unchanged.

## Approaches

- **Request header plus saved locale (picked).** Right at once after a switch and offline; emails and push use the saved locale.
- **Labels built only in the app.** Emails and push need them on the server anyway; several responses carry no range to format.
- **Saved locale only.** Wrong right after a switch and before sign-in.
