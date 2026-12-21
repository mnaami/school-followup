# Night and Day Design Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development or superpowers:executing-plans. Steps use checkboxes. TDD, commit per task.

**Goal:** Whole app in the approved wallet-style look, night and day.
**Architecture:** colors move from `AppColors` constants to a `ThemeExtension` with two instances, read as `context.colors`. App only: no backend, API or route change.
**Tech stack:** Flutter 3.35.7, Riverpod 3. No new dependency.
**Spec:** design system https://claude.ai/artifact/R1NuVPjxiqbaZ7QvcXbJrz (approved 2026-12-21); Task 1 puts a copy in the repo, which then rules.

## Global constraints

- Start after `feat/class-schedule` is on main. Branch `feat/night-day-design`.
- Values exactly from `tokens.json`. Text ≥ 4.5:1, control borders and icons ≥ 3:1, both themes, by test.
- Copy and behaviour unchanged. New strings in both ARBs. «حلقة» only. RTL and LTR.
- Recording a session: same or fewer taps, targets ≥ 48 dp.
- Existing assertions never weakened; tests may only change how they find widgets.
- Illustration only, not built: «التقارير», «بقي 3 أثمان…».
- No Paysera name, logo or icons. No secrets, no AI mention in commits. No push/PR without OK.

## Review focus

- Theme switched with a sheet or half-filled recording open → colors change, input stays.
- Hizb map, rating chips, attendance chips at night → every state still told apart.
- Native and web splash at night → no white flash.
- Header with a long mosque name, 360 dp, 1.3 text scale → no overflow, both languages.
- Phone theme changes while on "follow the phone" → app follows at once.

## Tasks

### Task 1: Two-theme tokens

Files: `docs/design/night-day/{tokens.json,screens-night.png,screens-day.png}`, `core/ui/tokens.dart`, `core/theme.dart`, all 42 files using `AppColors`, `design_system_guard_test.dart`, `tokens_test.dart`.
Produces: `AppPalette extends ThemeExtension<AppPalette>` (`.night`, `.day`), `extension on BuildContext { AppPalette get colors }`, `ThemeData buildTheme(AppPalette p, Brightness b)`.

- [ ] Tests: palette equals `tokens.json`; contrast of every documented pair, both themes; guard rejects `AppColors.` and raw colors in `lib/`.
- [ ] Day = today's values except renamed tokens, so the app looks the same after this task.
- [ ] Replace all ~260 uses, delete `AppColors`.

### Task 2: Choosing the theme

Files: `core/ui/app_theme_mode.dart`, `app.dart`, `more_page.dart`, `web/index.html`, Android `values-night/`, `tools/gen-brand-assets.sh`.
Produces: `appThemeModeProvider: Notifier<ThemeMode>`, stored in prefs `app_theme`, default `system`.

- [ ] «المظهر» row in «المزيد»: «حسب الهاتف», «نهاري», «ليلي» ("Follow phone", "Day", "Night"). Device only, not saved to the account.
- [ ] Status and navigation bar icons follow the theme. Night splash, web `theme-color`.
- [ ] Tests: default, each choice, restart, phone change live.

### Task 3: Shared components

Files: `core/ui/`: new `home_header.dart`, `quick_action.dart`, `grouped_card.dart`, `topic_disc.dart`, `large_title_page.dart`; restyled `app_list_row`, `status_pill`, `kpi_card`, `progress_bars`, `select_chip`, `states`; `shell/app_shell.dart`.

- [ ] Bottom bar: color only for the active tab, no filled shape.
- [ ] Large title shrinks into the bar on scroll; pages keep `AppBackButton`.
- [ ] Button and app bar font: fixed on `fix/ui-font-everywhere` (another session); not redone here, rebase once it is on main.
- [ ] Widget tests per component: both themes, both directions, 360 dp, 1.3 scale.

### Task 4: Homes

Files: `features/home/presentation/*`.

- [ ] Header: person and institution (tap = switch institution), one figure, up to 4 actions.
  - Teacher: recorded today; «تسجيل حصة», «طالب جديد», «المتابعة», «المزيد».
  - Admin only: students; «حلقة جديدة», «الأعضاء», «الإعدادات», «المزيد».
  - Parent: no figure and no actions, small header, child cards.
- [ ] Other KPIs become one compact row under the header; none is dropped.
- [ ] «تسجيل حصة» moves from the floating button into the header on the home only; the class page keeps its button.
- [ ] Existing home tests pass; new ones for actions per role.

### Task 5: Class, student, recording

Files: `features/{roster,progress,recording}/presentation/*`.

- [ ] Student and child page: large title, progress first, grouped facts, recent sessions.
- [ ] Night colors for hizb map, ratings, attendance; legend matches cells (test).
- [ ] Recording: restyle only, no layout move of chips or save bar.

### Task 6: Remaining screens

Files: `features/{auth,institutions,more,notifications,parents,children}/presentation/*`.

- [ ] Grouped lists with topic discs in «المزيد» and settings; sheets and dialogs in both themes.

### Task 7: Verify

- [ ] `flutter analyze`, `flutter test`; fresh whole-branch review, one fix wave.
- [ ] Walk every screen on web and `M7_Walkthrough`: night/day × Arabic/English; screenshots to the user.
- [ ] Ask before push/PR.

## Decided by the user (plan approved 2026-12-21)

1. Default theme: follow the phone.
2. «تسجيل حصة» moves into the home header; the class page keeps its button.
3. Halaka schedule is released first, this design after it.

## Unresolved questions

None.
