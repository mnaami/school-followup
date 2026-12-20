# Milestone 7: Design system and dashboards Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the app look and feel like a finished product before the pilot:
- direction B ("Modern clean") as tokens and a fully themed Material 3;
- the "Mihrab of progress" logo, app icon, splash and favicon;
- a small shared component set;
- a home screen per role, fed by two new read-only summary endpoints;
- all 21 existing screens restyled.

**Architecture:**
- **App:**
  - `lib/core/ui/tokens.dart` is the single source for color, type, spacing, radius and elevation. `lib/core/theme.dart` builds the whole `ThemeData` from it.
  - Shared widgets live in `lib/core/ui/`. Screens use them and never hard-code colors or radii.
  - A new `features/home` holds the three home views and their providers.
  - `core/router.dart` gets one `StatefulShellRoute` with the bottom bar. `/` becomes the home.
- **Backend:** a new `home` feature (`org.schoolfollowup.home.{api,domain}`) reads existing tables only.
  - `GET /api/v1/institutions/{iid}/home` gives the teacher and admin sections for the caller's roles there.
  - `GET /api/v1/me/home` gives the parent's children across institutions plus the latest notifications.
  - The follow-up rule, the new-hizb count and the attendance tally are pure classes in `progress/domain`. The class overview reuses them.
- **No new tables.** An index is added only if the timing test shows one is needed (Task 5).

**Tech Stack:**
- Spring Boot 4.2.1 / Java 25, Testcontainers (Postgres 17), springdoc. The client chain is `tools/gen-api-client.sh` (openapi-generator `dart-dio` v7.10.0).
- Flutter 3.35.7 / Dart 3.9.2, Riverpod 3 codegen, go_router 17.
- New app dependency: `flutter_svg` (the current 2.x).
- New dev dependencies: `flutter_launcher_icons` (the current 0.14.x) and `flutter_native_splash` (the current 2.4.x). Raster files are rendered from SVG with `rsvg-convert` (librsvg), a dev-time tool.

**Spec:** `docs/superpowers/specs/2026-12-20-m7-design-system-design.md` (binding; §9 settles the details). Mockups: `docs/design/m7/screens.html` (layouts), `logos.html` (concept 2), `directions.html` (option B).

## Global Constraints

- **Direction B:**
  - white and light-grey surfaces, one teal accent `#0D9488`;
  - big numbers, dashboard cards, generous spacing;
  - radii: cards 16, rows 14, pills fully rounded.
- **Brand:**
  - The name stays **متابعة الحفظ**. The tagline for lockups is «لحلقات تحفيظ القرآن».
  - The logo is concept 2: a mihrab arch outline, three rising bars inside, and a gold light `#F59E0B` on light, `#FCD34D` on teal. At small sizes the bars reduce to one bar.
- **Own design system:** no third-party UI kit and no Figma. Every color, size and radius in `lib/features/**` comes from `lib/core/ui/tokens.dart` or the theme.
- **Fonts:**
  - IBM Plex Sans Arabic for the UI (bundled: weights 400 and 600 only, so the type scale uses only those).
  - Amiri Quran for surah names and ranges.
  - Tajawal in the mockups is a stand-in; do not add it.
- **Arabic only, RTL.** Every new string goes in `app/lib/l10n/app_ar.arb`.
  - Never `a / b` for counts: use «a من b» (ARB `countOf`), which reads correctly in RTL.
  - Icons that point must follow the reading direction.
- **WCAG AA** for body text. Touch targets are at least 48 dp. Recording a session must take the same number of taps or fewer than today.
- **Behavior:** no flow, route or copy meaning changes, except:
  - `/` becomes the home;
  - the new `/more` and `/i/:iid/follow-up` routes, which the spec's "More" tab and «عرض الكل» need.
- **Existing tests:** a test may change how it finds widgets, never what it asserts. Keep every existing `Key(...)`.
  - The only assertion changes allowed are the landing locations the spec changes (`/` is now the home, not `/children` or `/i/<iid>/classes`). Each is listed in Task 9.
- **No dark mode, no iOS assets, no HTML emails, no timetable, no gamification.** The macOS dev build is left as is.
- **Backend rules:**
  - Tenant endpoints call `TenantAccess` first. No active membership → 404, never 403.
  - The parent data path goes through `parent_student` links only, and parent DTOs never carry `privateNote`.
  - The home endpoints answer in **under 300 ms** at about 40 students per class and about 500 per institution.
- **Contract chain** after any API change:
  1. `cd backend && UPDATE_OPENAPI=1 ./gradlew test --tests '*OpenApiContractIT'`
  2. `tools/gen-api-client.sh`
  3. `cd app && dart run build_runner build -d`
  4. Commit `app/openapi.json`, `app/packages/api_client` and the regenerated `*.g.dart` together, so `client-drift` stays green.

  Every operation gets an explicit lowerCamelCase `operationId`.
- **CI gates stay green:** `./gradlew check`, `flutter analyze` (0 issues), `flutter test`, and client drift. Release builds keep working with `tools/prepare-firebase.sh` and the `env/firebase.*.json` dart-defines.
- **Git:**
  - Branch `feat/m7-design-system`.
  - Small Conventional Commits.
  - No AI attribution and no `Co-Authored-By` trailer.

## Review Focus

1. **An institution far from UTC** (for example `Pacific/Kiritimati`, UTC+14). "Today", "recorded today" and the 7-day, 30-day and month windows follow the institution's calendar day, not the server's. Owner: Task 5 (`todayUsesInstitutionTimezone`).
2. **A student moved to another class during the window.** The absence rule only looks at records in the current class. The 14-day rule counts from the current enrolment's start, so a fresh move is skipped. Owner: Task 5 (`movedStudentJudgedInCurrentClassOnly`).
3. **A shared tablet.** A user signs out and another signs in, or a user switches institution. The previous user's or institution's home numbers and children never flash. Owner: Task 8 (`userSwitchNeverShowsPreviousHome`, `switchingInstitutionReloadsHome`).
4. **A 360 dp phone with long Arabic names and large numbers** (a 30-letter name, 128 students, 99+ unread). No overflow stripes, and KPI values stay on one line. Owner: Task 3 (`kpiCardFitsAt360`) and Task 8 (`teacherHomeFitsAt360WithLongNames`).
5. **A brand-new institution, a teacher with no classes, a class with no students.** Rates show «—» (null from the API), never `0%` or `NaN`, and each section shows its empty state with the next action. Owner: Task 5 (`emptyInstitutionHasNullRates`) and Task 8 (`nullRatesShowDash`, `teacherWithoutClassesSeesEmptyState`).

---

### Task 1: App — design tokens and the themed Material 3

**Files:**
- Create: `app/lib/core/ui/tokens.dart`.
- Modify:
  - `app/lib/core/theme.dart`: rewrite `buildTheme()`. Remove `seedColor`; keep `uiFontFamily`, `quranFontFamily` and `quranTextStyle`.
  - `app/lib/core/ui/warning_colors.dart`: delete it. Its users (`class_overview_page.dart`, `hizb_map.dart`, `history_timeline.dart`) switch to `AppColors.warn` / `AppColors.warnStrong`.
- Test: `app/test/core/tokens_test.dart`, `app/test/core/theme_test.dart`.

**Interfaces:**
- Produces, in `tokens.dart` (all `abstract final class` with `static const`):
  - **`AppColors`:**
    - `accent = Color(0xFF0D9488)`: brand teal, used for the logo, splash, icon background and progress fills;
    - `primary = Color(0xFF0F766E)`: buttons, links, the selected tab and the highlighted KPI. White on it is 5.5:1; white on `accent` is only 3.7:1, which fails AA for small text;
    - `primarySoft = Color(0xFFCCFBF1)`, `onPrimarySoft = Color(0xFF115E59)`;
    - `gold = Color(0xFFF59E0B)`, `goldOnTeal = Color(0xFFFCD34D)`;
    - `background = Color(0xFFF8FAFC)`, `surface = Color(0xFFFFFFFF)`, `surfaceMuted = Color(0xFFF1F5F9)`;
    - `border = Color(0xFFE2E8F0)`, `borderStrong = Color(0xFFCBD5E1)`;
    - `textPrimary = Color(0xFF0F172A)`, `textSecondary = Color(0xFF475569)`;
    - `textMuted = Color(0xFF64748B)`: on `surface` only;
    - `ok = Color(0xFF166534)`, `okSoft = Color(0xFFDCFCE7)`;
    - `warn = Color(0xFF92400E)`, `warnSoft = Color(0xFFFEF3C7)`, `warnStrong = Color(0xFFB45309)`: icons and bars, not small text;
    - `bad = Color(0xFFB91C1C)`, `badSoft = Color(0xFFFEE2E2)`.
  - **`AppSpace`:** `xs = 4.0`, `sm = 8.0`, `md = 12.0`, `lg = 16.0`, `xl = 24.0`, `xxl = 32.0`.
  - **`AppRadius`:** `card = 16.0`, `row = 14.0`, `input = 12.0`, `pill = 999.0`. Also `BorderRadius` helpers `cardAll`, `rowAll`, `inputAll`, `pillAll`.
  - **`AppElevation`:** `flat = 0.0` (cards use a 1 px `border` instead of a shadow), `raised = 2.0` (FAB, sticky action bar), `overlay = 6.0` (dialogs, sheets).
  - **`AppSize`:** `minTouch = 48.0`, `avatar = 40.0`, `progressBar = 8.0`, `bottomBar = 72.0`.
  - **`AppType`** (`TextStyle`s with no color, so the theme colors them; weights only `w400`/`w600`):
    - `kpiValue` 28/w600/height 1.1;
    - `titleLarge` 20/w600;
    - `titleMedium` 16/w600;
    - `bodyLarge` 16/w400;
    - `bodyMedium` 14/w400;
    - `bodySmall` 13/w400;
    - `labelLarge` 14/w600;
    - `labelMedium` 12/w600.
  - `double contrastRatio(Color a, Color b)`: the WCAG relative-luminance ratio, used by the test and nowhere else.
- Produces: `buildTheme()`, a light `ThemeData` with `useMaterial3: true`, `fontFamily: uiFontFamily` and `scaffoldBackgroundColor: AppColors.background`.
  - **`colorScheme`** (`ColorScheme.light`):
    - `primary: AppColors.primary`, `onPrimary: white`;
    - `primaryContainer: primarySoft`, `onPrimaryContainer: onPrimarySoft`;
    - `secondary: accent`, `tertiary: gold`, `error: bad`;
    - `surface: surface`, `onSurface: textPrimary`, `onSurfaceVariant: textSecondary`;
    - `outline: borderStrong`, `outlineVariant: border`.
  - **`textTheme`:** from `AppType`, colored `textPrimary`; `bodySmall` is colored `textSecondary`.
  - **Component themes:**
    - `appBarTheme`: surface background, elevation 0, `scrolledUnderElevation` 0, `titleTextStyle` titleLarge, `centerTitle` false.
    - `cardTheme`: surface, elevation `flat`, shape radius `card` with side `border`, margin 0.
    - `listTileTheme`: radius `row`, `minVerticalPadding` `sm`, `contentPadding` horizontal `lg`.
    - `inputDecorationTheme`: filled `surface`, outline radius `input` (`border` enabled, `primary` 2 px focused, `bad` error), `contentPadding` `lg`.
    - `filledButtonTheme` and `elevatedButtonTheme`: `minimumSize Size(64, 48)`, radius `input`, `labelLarge`.
    - `outlinedButtonTheme` and `textButtonTheme`: `minimumSize Size(48, 48)`.
    - `chipTheme`: `StadiumBorder`, `labelMedium`.
    - `navigationBarTheme`: height `AppSize.bottomBar`, surface background, indicator `primarySoft`, selected icon and label `primary`, unselected `textSecondary`.
    - `floatingActionButtonTheme`: background `primary`, foreground white, elevation `raised`, `StadiumBorder`.
    - `dialogTheme`: radius `card`.
    - `bottomSheetTheme`: top radius `card`.
    - `snackBarTheme`: floating, radius `input`, background `textPrimary`.
    - `segmentedButtonTheme`: `minimumSize` 48.
    - `progressIndicatorTheme`: color `accent`, `linearTrackColor` `surfaceMuted`.
    - `dividerTheme`: color `border`.

- [ ] **Step 1: Failing tests.**
  - `tokens_test.dart`:
    - `bodyTextMeetsAA`: `contrastRatio` ≥ 4.5 for
      - (`textPrimary`, `surface`), (`textPrimary`, `background`);
      - (`textSecondary`, `surface`), (`textSecondary`, `background`), (`textSecondary`, `surfaceMuted`);
      - (`textMuted`, `surface`);
      - (white, `primary`);
      - (`onPrimarySoft`, `primarySoft`), (`ok`, `okSoft`), (`warn`, `warnSoft`), (`bad`, `badSoft`).
    - `accentIsTheBrandTeal`: `AppColors.accent == const Color(0xFF0D9488)`.
    - `radiiMatchDirectionB`: card 16, row 14, pill 999.
  - `theme_test.dart`:
    - `schemeComesFromTokens`: `primary == AppColors.primary`, `secondary == AppColors.accent`, and `scaffoldBackgroundColor == AppColors.background`.
    - `cardsAreRoundedAndFlat`: the shape is a `RoundedRectangleBorder` with radius 16, and elevation 0.
    - `buttonsAreAtLeast48`: the filled button's `minimumSize` height is 48.
    - `uiFontIsPlex`.
    - `plainMaterialWidgetsLookLikeB`: pump `Scaffold(appBar: AppBar(...), body: Card(...), bottomNavigationBar: NavigationBar(...))`. Assert the resolved `Material` colors equal the tokens: app bar `surface`, card `surface`.
- [ ] **Step 2: Run** `cd app && flutter test test/core/tokens_test.dart test/core/theme_test.dart`. Expected: FAIL (no `tokens.dart`).
- [ ] **Step 3: Implement** `tokens.dart` and `buildTheme()`. Replace the three `warning_colors.dart` imports.
- [ ] **Step 4:** `flutter analyze` (0 issues) and `flutter test` (all green, existing tests unchanged).
- [ ] **Step 5: Commit** `feat(app): add design tokens and a themed Material 3`.

### Task 2: App — logo widget and brand assets

**Files:**
- Create, under `app/assets/brand/`, the SVG sources (viewBox `0 0 120 120`; geometry copied from `logos.html` concept 2):
  - `mark.svg` (on light):
    - arch: `<path d="M22 104 V58 C22 36 40 22 60 10 C80 22 98 36 98 58 V104 Z" fill="none" stroke="#0D9488" stroke-width="7" stroke-linejoin="round"/>`;
    - bars: `<rect x="36" y="80" width="12" height="18" rx="3" fill="#99F6E4"/>`, `<rect x="54" y="66" width="12" height="32" rx="3" fill="#2DD4BF"/>`, `<rect x="72" y="50" width="12" height="48" rx="3" fill="#0D9488"/>`;
    - light: `<circle cx="60" cy="34" r="5" fill="#F59E0B"/>`.
  - `mark_on_teal.svg`: the same, with stroke `#FFFFFF` width 8, bars `#CCFBF1` / `#99F6E4` / `#FFFFFF`, and light `#FCD34D` r 5.5.
  - `mark_small.svg` (one bar, on teal): arch stroke `#FFFFFF` width 10, plus `<rect x="52" y="56" width="16" height="42" rx="4" fill="#FFFFFF"/>`.
  - `mark_small_light.svg`: the same with `#0D9488`.
  - `icon_foreground.svg`: `mark_on_teal.svg` scaled to the 66 % adaptive-icon safe zone on a 108-unit canvas, transparent background.
  - `icon_monochrome.svg`: arch plus three bars, all `#FFFFFF`, no light.
  - `icon_full.svg`: a `#0D9488` rounded square (rx 26) with `mark_on_teal` centred, for the web and legacy icons.
  - `png/` holds the rendered outputs, committed.
- Create: `tools/gen-brand-assets.sh`. It renders the PNGs with `rsvg-convert` (`icon_full` 1024, `icon_foreground` 1024, `icon_monochrome` 1024, `mark_on_teal` 288 for the Android 12 splash, `mark_on_teal` 512 for the splash), then runs `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`. It fails with a clear message if `rsvg-convert` is missing.
- Create:
  - `app/flutter_launcher_icons.yaml`:
    - `android: true`, `ios: false`, `macos: false`;
    - `image_path: assets/brand/png/icon_full.png`;
    - `adaptive_icon_background: "#0D9488"`, `adaptive_icon_foreground: assets/brand/png/icon_foreground.png`, `adaptive_icon_monochrome: assets/brand/png/icon_monochrome.png`;
    - `web: generate: true, image_path: assets/brand/png/icon_full.png, background_color: "#0D9488", theme_color: "#0D9488"`.
  - `app/flutter_native_splash.yaml`: `color: "#0D9488"`, `image: assets/brand/png/mark_on_teal_512.png`, `android_12: {color: "#0D9488", image: assets/brand/png/mark_on_teal_288.png}`, `web: false`, `ios: false`.
- Create:
  - `app/lib/core/ui/app_logo.dart`;
  - `app/lib/core/brand/web_splash.dart` (conditional export of `web_splash_io.dart` no-op / `web_splash_web.dart`, the same pattern as `token_store.dart`).
- Modify:
  - `app/pubspec.yaml`: `flutter_svg` dependency, the two dev dependencies, and `assets: [assets/brand/]`.
  - `app/web/index.html`: an inline `<div id="splash">` (full-screen `#0D9488`, the `mark_on_teal` SVG inlined at 96 px, «متابعة الحفظ» under it in white, `dir="rtl"`) and `<meta name="theme-color" content="#0D9488">`.
  - `app/web/manifest.json`: `theme_color` and `background_color` `#0D9488`, with the icons regenerated.
  - `app/web/favicon.png` and `app/web/icons/*`: regenerated.
  - `app/lib/main.dart`: call `removeWebSplash()` after the first frame.
  - `android/app/src/main/res/**`: generated.
  - `app/README.md`: how to regenerate brand assets.
- Test: `app/test/core/app_logo_test.dart`.

**Interfaces:**
- Produces:
  - `enum AppLogoVariant { onLight, onTeal }`.
  - `AppLogo({Key? key, double size = 48, AppLogoVariant variant = AppLogoVariant.onLight})`:
    - draws `SvgPicture.asset`, choosing `mark_small*.svg` when `size < 40` and `mark*.svg` otherwise;
    - is wrapped in `Directionality(textDirection: TextDirection.ltr)`, so the bars always rise left to right as drawn, and is never mirrored;
    - has the semantics label `l.appTitle`.
  - `BrandLockup({Key? key, bool showTagline = true, AppLogoVariant variant = AppLogoVariant.onLight})`: the logo on a `primary` rounded tile (radius 14) plus «متابعة الحفظ» (`titleLarge`) and the tagline «لحلقات تحفيظ القرآن» (`bodySmall`). New ARB key `appTagline`.
  - `BrandSplash({Key? key})`: full-screen `AppColors.accent` with `AppLogo(size: 96, variant: onTeal)` and the name. It is used while the session restores (Task 9).
  - `void removeWebSplash()`.

- [ ] **Step 1: Failing tests** in `app_logo_test.dart`:
  - `largeLogoUsesFullMark`: `AppLogo(size: 48)` → the `SvgPicture`'s asset is `assets/brand/mark.svg`.
  - `smallLogoReducesToOneBar`: `size: 24` → `mark_small_light.svg`; `size: 24, variant: onTeal` → `mark_small.svg`.
  - `logoIsNeverMirrored`: inside an RTL `Directionality`, the logo's nearest `Directionality` is LTR.
  - `lockupShowsNameAndTagline`: finds «متابعة الحفظ» and «لحلقات تحفيظ القرآن».
  - `logoHasSemanticsLabel`.
- [ ] **Step 2: Run** `flutter test test/core/app_logo_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement** the widgets and the SVGs. Run `tools/gen-brand-assets.sh`, then check:
  - `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` exists and has a `<monochrome>` layer;
  - `res/values-v31/styles.xml` has the teal splash.
- [ ] **Step 4:** `flutter analyze`, `flutter test`, and `flutter build web` succeed. Open the built `index.html` to see the teal splash with the name.
- [ ] **Step 5: Commit** `feat(app): add the mihrab logo, app icons and splash`.

### Task 3: App — shared components

**Files:**
- Create in `app/lib/core/ui/`:
  - `kpi_card.dart`, `app_list_row.dart`, `status_pill.dart`, `section_header.dart`;
  - `progress_bars.dart`;
  - `states.dart` (empty, skeleton, error);
  - `sticky_action_bar.dart`;
  - `initial_avatar.dart`;
  - `format_number.dart`, `format_date.dart`.
- Modify:
  - `core/ui/format_percent.dart`: add `{int decimals = 1}`.
  - `core/ui/problem_mapper.dart`: `LoadError` keeps its constructor and keys and renders `ErrorState`.
  - `features/notifications/presentation/notifications_page.dart`: its relative-date code moves to `format_date.dart`.
  - `app_ar.arb`: new keys.
- Test: `app/test/core/ui/components_test.dart`, `app/test/core/ui/rtl_numbers_test.dart`.

**Interfaces:**
- Produces:
  - **`KpiCard`** `({Key? key, required String label, required String value, String? delta, KpiTone deltaTone = KpiTone.neutral, bool highlighted = false, IconData? icon, VoidCallback? onTap})`, with `enum KpiTone { up, down, neutral }`.
    - The value is `AppType.kpiValue` in a `FittedBox(fit: BoxFit.scaleDown)` with `maxLines: 1`.
    - `highlighted` → `primary` background with white text.
    - The delta shows `▲`/`▼` plus the text: `ok` color for up, `bad` for down.
  - **`AppListRow`** `({Key? key, String? avatarText, Widget? leading, required String title, String? subtitle, Widget? trailing, VoidCallback? onTap})`.
    - It is a card-like row, radius `row`, at least 56 high.
    - The leading slot defaults to `InitialAvatar(avatarText)` when `avatarText` is set.
    - The title and subtitle use `maxLines: 1` with ellipsis.
  - **`InitialAvatar`** `(String name, {Key? key, double size = AppSize.avatar})`: the first letter of the name on `primarySoft` / `onPrimarySoft`.
  - **`StatusPill`** `({Key? key, required String label, required PillTone tone})`, with `enum PillTone { ok, warn, bad, muted }`. Colors (fg/bg): ok `ok`/`okSoft`; warn `warn`/`warnSoft`; bad `bad`/`badSoft`; muted `textSecondary`/`surfaceMuted`. `StadiumBorder`.
  - **`SectionHeader`** `({Key? key, required String title, String? actionLabel, VoidCallback? onAction, Key? actionKey})`.
  - **`AppProgressBar`** `({Key? key, required double value, Color? color, double height = AppSize.progressBar})`: value clamped to 0..1, color default `accent`, fills from the start edge (right in RTL).
  - **`SegmentedProgressBar`** `({Key? key, required List<ProgressSegment> segments, double height = AppSize.progressBar})`, with `ProgressSegment(double fraction, PillTone tone)`. Segments are drawn from the start edge; fractions summing over 1 are clamped.
  - **`EmptyState`** `({Key? key, required IconData icon, required String title, String? message, String? actionLabel, VoidCallback? onAction, Key? actionKey})`.
  - **`SkeletonList`** `({Key? key, int itemCount = 6, double itemHeight = 64})`: static grey blocks (`surfaceMuted`, radius `row`) with **no repeating animation**, so `pumpAndSettle` still settles, and a semantics label `l.loading`.
  - **`ErrorState`** `({Key? key, required String message, required VoidCallback onRetry})`: the retry button keeps key `Key('retry')` (the key `LoadError` uses today).
  - **`StickyActionBar`** `({Key? key, required String label, required VoidCallback? onPressed, bool busy = false, Key? buttonKey})`:
    - surface background, top border, elevation `raised`, in `SafeArea`;
    - a full-width `FilledButton` at least 48 high;
    - when busy, a spinner replaces the label but the semantics label stays (like `SubmitButton`).
  - **Formatting:**
    - `String formatHizb(num value)`: one decimal, with a trailing `.0` dropped (`37.0` → `37`, `2.5` → `2.5`), Western digits.
    - `String formatPercent(double fraction, AppLocalizations l, {int decimals = 1})`.
    - `String formatRelativeDate(DateTime date, DateTime today, AppLocalizations l)`: «اليوم», «أمس», a weekday name within 6 days, else `yyyy-MM-dd`. The notifications page keeps its output.
- **New ARB keys** (exact values):
  - `countOf`: `"{done} من {total}"`;
  - `hizbOfTotal`: `"{count} من {total} حزبًا"`;
  - `noValue`: `"—"`;
  - `loading`: `"جارٍ التحميل"`;
  - `retry` (reuse the existing key if there is one);
  - `seeAll`: `"عرض الكل"`.

- [ ] **Step 1: Failing tests.**
  - `components_test.dart`:
    - `kpiCardShowsLabelValueDelta`;
    - `highlightedKpiIsPrimaryWithWhiteText`;
    - `kpiCardFitsAt360`: at a 360×640 surface, a 2-column grid of four `KpiCard`s with value `'128'` and label «حصص مسجّلة اليوم» → `tester.takeException()` is null;
    - `pillTonesUseTokenPairs`: each tone's text and background colors equal the token pairs above;
    - `listRowShowsInitialAvatarAndEllipsizesLongTitle`: a 60-character title → one line, no overflow;
    - `sectionHeaderActionFires`;
    - `progressBarFillsFromStartInRtl`: value 0.25 in RTL → the fill's right edge equals the track's right edge;
    - `segmentedBarClampsOverflow`;
    - `emptyStateActionFires`;
    - `skeletonSettles`: `pumpAndSettle` completes;
    - `errorStateRetryFires`;
    - `stickyBarIsAtLeast48AndKeepsLabelWhenBusy`;
    - `formatHizbDropsTrailingZero`: `37.0 → '37'`, `2.55 → '2.6'`, `0 → '0'`;
    - `relativeDates`.
  - `rtl_numbers_test.dart` (the anti-goal guard):
    - `countOfReadsDoneThenTotalInRtl`:

      ```dart
      // Render KpiCard(label: 'x', value: l.countOf(1, 3)) inside the app's RTL theme.
      final text = l.countOf(1, 3);
      expect(text, '1 من 3');
      final p = tester.renderObject<RenderParagraph>(find.text(text));
      final one = p.getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 1)).single;
      final three = p.getBoxesForSelection(TextSelection(baseOffset: text.length - 1, extentOffset: text.length)).single;
      expect(one.left, greaterThan(three.left)); // "1" is read first, on the right
      ```

    - `hizbOfTotalReadsCountFirst`: `l.hizbOfTotal('37', 60)`; "37" is to the right of "60".
    - `arbHasNoSlashFractions`: read `lib/l10n/app_ar.arb`; no value matches `RegExp(r'\}\s*/\s*\{')`.
- [ ] **Step 2: Run** `flutter test test/core/ui`. Expected: FAIL.
- [ ] **Step 3: Implement.** Components read colors and sizes only from `tokens.dart` and the theme. Run `flutter gen-l10n` (it runs on build).
- [ ] **Step 4:** `flutter analyze` and `flutter test` (the existing `LoadError` and notifications tests stay green).
- [ ] **Step 5: Commit** `feat(app): add the shared UI components`.

### Task 4: Backend — follow-up, new-hizb and attendance rules (pure)

**Files:**
- Create in `backend/src/main/java/org/schoolfollowup/progress/domain/`:
  - `FollowUpReason.java`;
  - `FollowUpRules.java`;
  - `AttendanceTally.java`;
  - `NewHizbCounter.java`.
- Test:
  - `backend/src/test/java/org/schoolfollowup/progress/domain/FollowUpRulesTest.java`;
  - `AttendanceTallyTest.java`;
  - `NewHizbCounterTest.java`.

**Interfaces:**
- Produces:
  - `enum FollowUpReason { ABSENT_TWICE, WEAK_REVISION, NO_NEW_MEMORIZATION }`. The declaration order is the priority order.
  - `final class FollowUpRules`:
    - `static final int NO_NEW_DAYS = 14;`
    - `static LocalDate windowStart(LocalDate today)`: returns `today.minusDays(13)`, the 14 days that include today.
    - `record Input(List<Attendance> lastTwoNewestFirst, List<LocalDate> attendedDates, @Nullable LocalDate lastNewEntryDate, LocalDate enrolledOn, boolean weakRevision)`:
      - `lastTwoNewestFirst`: the student's own last ≤ 2 attendance rows in the class, of any status;
      - `attendedDates`: the dates of PRESENT or LATE rows in the class;
      - `lastNewEntryDate`: the newest NEW entry of any rating;
      - `enrolledOn`: the start date of the open enrolment in the class.
    - `static Optional<FollowUpReason> evaluate(Input in, LocalDate today)`. The first match wins:
      1. `ABSENT_TWICE`: exactly 2 records, both `ABSENT`. EXCUSED, LATE and PRESENT break it.
      2. `WEAK_REVISION`: `weakRevision`.
      3. `NO_NEW_MEMORIZATION`: all three of
         - `!enrolledOn.isAfter(today.minusDays(14))`;
         - some attended date ≥ `windowStart(today)`;
         - `lastNewEntryDate == null || lastNewEntryDate.isBefore(windowStart(today))`.
  - `record AttendanceTally(long present, long absent)`:
    - PRESENT and LATE are counted in `present`, ABSENT in `absent`, and EXCUSED in neither (the queries do the counting).
    - `@Nullable Double rate()`: `present / (present + absent)`, or null when the sum is 0.
    - `AttendanceTally plus(AttendanceTally o)`.
  - `final class NewHizbCounter`:
    - `record Segment(int fromIdx, int toIdx, LocalDate memorizedOn)`;
    - `record NewEntry(int fromIdx, int toIdx, LocalDate entryDate)`: NEW entries whose level counts as memorized;
    - `static double hizb(QuranStructure q, List<Segment> segments, List<NewEntry> entries, LocalDate monthStart, LocalDate today)`: for each segment with `memorizedOn` in `[monthStart, today]`, take the ayahs of the segment covered by a NEW entry dated exactly `memorizedOn`; sum `RangeSet.weight(q) × 60`.
      - It is unrounded; callers round the total to one decimal.
      - Ayahs first memorized before the month, or first set by a BASELINE (no NEW entry on that date), contribute 0. That is the spec's "only newly covered ayahs, baselines excluded".

- [ ] **Step 1: Failing tests.** Let `T = 2026-12-22`.
  - `FollowUpRulesTest`:
    - `absentInLastTwoRecordsFlags`: `[ABSENT, ABSENT]` → `ABSENT_TWICE`.
    - `excusedIsNeverAbsent`: `[ABSENT, EXCUSED]` → empty; `[EXCUSED, ABSENT]` → empty.
    - `lateBreaksTheAbsenceRun`: `[ABSENT, LATE]` → empty.
    - `fewerThanTwoRecordsNeverFlaggedForAbsence`: `[ABSENT]` → empty.
    - `weakRevisionFlags`.
    - `attendingWithoutNewFor14DaysFlags`: attended `[T-13]` (LATE counts), `lastNew = T-14`, enrolled `T-30` → `NO_NEW_MEMORIZATION`.
    - `newEntryOnDay14Clears`: `lastNew = T-13` → empty.
    - `attendanceOutsideWindowDoesNotCount`: attended only `[T-14]` → empty.
    - `neverAttendingIsNotFlaggedForNoNew`: attended `[]` → empty.
    - `enrolledUnder14DaysSkipped`: enrolled `T-13` → empty; enrolled `T-14` → `NO_NEW_MEMORIZATION`.
    - `firstReasonWins`: absent + weak + noNew → `ABSENT_TWICE`; weak + noNew → `WEAK_REVISION`.
  - `AttendanceTallyTest`:
    - `rateIsPresentOverPresentPlusAbsent`: `(9, 1).rate() == 0.9`;
    - `rateNullWhenNothingCountable`: `(0, 0).rate() == null`;
    - `plusAdds`.
  - `NewHizbCounterTest` (Hafs structure, loaded with `QuranCsvLoader.load(Riwaya.HAFS, new DefaultResourceLoader())` as in `ProgressCalculatorTest`):
    - `wholeHizbIsOne`: hizb 2's range memorized on `T-1` by a NEW entry on `T-1` → `1.0` (within 1e-9).
    - `rememorizedRangeCountsZero`: segment `memorizedOn` last month, NEW entry this month → `0`.
    - `baselineCountsZero`: segment `memorizedOn = T-2`, no NEW entry that day → `0`.
    - `onlyNewlyCoveredPart`: hizb 2's first half known since last month, then a NEW entry over all of hizb 2 on `T-1` (segments: first half old, second half `T-1`) → `0.5`.
    - `segmentsBeforeMonthStartIgnored`.
- [ ] **Step 2: Run** `cd backend && ./gradlew test --tests '*FollowUpRulesTest' --tests '*AttendanceTallyTest' --tests '*NewHizbCounterTest'`. Expected: FAIL.
- [ ] **Step 3: Implement** the four classes. They are pure: no Spring and no repositories.
- [ ] **Step 4:** Run `./gradlew test`. Expected: green.
- [ ] **Step 5: Commit** `feat(api): add the follow-up, attendance and new-hizb rules`.

### Task 5: Backend — the institution home endpoint, then the client

**Files:**
- Create:
  - `progress/domain/FollowUpService.java`: it loads the inputs for `FollowUpRules`. It is in `progress` so the class overview (Task 7) can use it.
  - `home/domain/StaffHomeService.java`, `home/domain/StaffHome.java` (the domain records).
  - `home/api/HomeController.java`, `home/api/HomeDtos.java`.
- Modify, adding queries (all native or JPQL, scoped by `institution_id`; spec values in comments):
  - **`sessions/infra/SessionStudentRepository`:**
    - `List<LastAttendance> lastTwoPerStudent(UUID iid, Collection<UUID> classIds)`: `row_number() over (partition by ss.student_id, s.class_id order by s.date desc, s.created_at desc, s.id desc)`, keeping rows with `rn <= 2`. Projection: `studentId, classId, attendance, rn`.
    - `List<StudentClassDate> attendedBetween(UUID iid, Collection<UUID> classIds, LocalDate from, LocalDate to)`: distinct `(student_id, class_id, date)` where attendance is in `('PRESENT','LATE')`.
    - `Tally tallyForClasses(UUID iid, Collection<UUID> classIds, LocalDate from, LocalDate to)`: `count(*) filter (where attendance in ('PRESENT','LATE'))` as present and `count(*) filter (where attendance = 'ABSENT')` as absent.
    - `Tally tallyForInstitution(UUID iid, LocalDate from, LocalDate to)`.
  - **`sessions/infra/SessionRepository`:**
    - `List<ClassDate> lastSessionDates(UUID iid, Collection<UUID> classIds)` (`max(date)` per class);
    - `long countByInstitutionIdAndDateBetween(UUID iid, LocalDate from, LocalDate to)`.
  - **`sessions/infra/QuranEntryRepository`:**
    - `List<StudentDate> lastNewDates(Collection<UUID> studentIds)` (`max(entry_date)` where `kind = 'NEW'`);
    - `List<NewSlice> newMemorizedSince(Collection<UUID> studentIds, LocalDate from)`: joins `rating_scale_level` with `counts_as_memorized`, `kind = 'NEW'`, `entry_date >= :from`. Projection: `studentId, riwaya, fromIdx, toIdx, entryDate`.
  - **`progress/infra/SegmentRepository`:** `List<StudentQuranSegment> findByStudentIdInAndMemorizedOnGreaterThanEqual(Collection<UUID> ids, LocalDate from)`.
  - **`roster/infra/StudentRepository`:** `long countByInstitutionIdAndActive(UUID iid, boolean active)`.
  - **`notifications/domain/NotificationService`:** `public long unreadCount(UUID userId)`, which wraps the existing `countByUserIdAndReadAtIsNull`.
- Test:
  - `home/api/HomeIT.java`, `home/api/HomeTimingIT.java`;
  - a new row in `isolation/TenantIsolationIT.ROWS`;
  - the regenerated `app/openapi.json`.

**Interfaces:**
- Consumes:
  - from Task 4: `FollowUpRules`, `AttendanceTally`, `NewHizbCounter`;
  - `ProgressService.forStudents(Institution, List<Student>)` and `ProgressService.institution(UUID)`;
  - `ClassService.list(iid, false)`, which gives `ClassView(group, studentCount, teacherIds)`;
  - `StudentRepository.findEnrolledOn(iid, classId, today)`;
  - `EnrollmentRepository.findByStudentIdInAndEndDateIsNull`;
  - `InvitationRepository.findPending(iid, now)`;
  - `TenantAccess.member(iid)`.
- Produces:
  - `FollowUpService.evaluate(UUID iid, LocalDate today, Map<UUID, UUID> classOfStudent, Map<UUID, Progress> progressOf) -> Map<UUID, FollowUpReason>`:
    - `weakRevision` = `progress.needsRevision().stream().anyMatch(RevisionItem::weak)`;
    - it issues a fixed number of queries whatever the student count.
  - **`GET /api/v1/institutions/{iid}/home`** (`operationId = "getInstitutionHome"`, `@Tag(name = "home")`) → `HomeDtos.HomeResponse`:
    - `HomeResponse(UUID institutionId, String institutionName, LocalDate today, @Nullable TeacherHome teacher, @Nullable AdminHome admin, int unreadNotifications)`.
      - `teacher` is present iff the caller has `TEACHER` there.
      - `admin` is present iff the caller has `ADMIN`.
    - `TeacherHome(int classCount, int recordedTodayCount, @Nullable BigDecimal attendanceRate7d, @Nullable BigDecimal attendanceRatePrevious7d, BigDecimal newHizbThisMonth, int followUpCount, List<HomeClassDto> classes, List<FollowUpDto> followUp)`.
    - `HomeClassDto(UUID classId, String name, int studentCount, boolean recordedToday, @Nullable LocalDate lastSessionDate)`.
    - `FollowUpDto(UUID studentId, String firstName, String lastName, UUID classId, String className, FollowUpReason reason)`.
    - `AdminHome(int studentCount, int classCount, int sessionsLast7Days, @Nullable BigDecimal attendanceRate7d, List<StaleClassDto> staleClasses, int pendingInvitations)`.
    - `StaleClassDto(UUID classId, String name, @Nullable LocalDate lastSessionDate)`.
    - Rates are 0..1 fractions at 4 dp HALF_UP. `newHizbThisMonth` has scale 1, HALF_UP.
  - **Rules** (`today = LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())))`; every window is keyed on `session.date` / `entry_date`):
    - **Teacher classes:** non-archived classes whose `teacherIds` contain the caller, by name. `studentCount` comes from `ClassView`.
    - **Recorded today and last session:** `recordedToday = lastSessionDate != null && !lastSessionDate.isBefore(today)`. `recordedTodayCount` counts those classes.
    - **Attendance:** `attendanceRate7d` is the tally over the teacher's classes for `[today-6, today]`; `attendanceRatePrevious7d` is the tally for `[today-13, today-7]`.
    - **Students:** those enrolled on `today` in the teacher's classes.
    - **New hizb:** `newHizbThisMonth` = Σ over students of `NewHizbCounter.hizb(...)`.
      - `monthStart = today.withDayOfMonth(1)`.
      - Only segments and entries in the student's effective riwaya count, the same filter as `forStudents`.
      - The total is rounded to 1 dp.
    - **Follow-up:** `followUp` is **every** flagged student, sorted by reason priority, then `lastName`, `firstName`, `id`. `followUpCount` = its size. The app shows the first 5.
    - **Admin totals:**
      - `studentCount` = active students;
      - `classCount` = non-archived classes;
      - `sessionsLast7Days` = sessions dated `[today-6, today]`;
      - `attendanceRate7d` = the institution tally for `[today-6, today]`.
    - **Stale classes:** `staleClasses` are non-archived classes whose `lastSessionDate` is null or ≤ `today-7`. Ordered nulls first, then by `lastSessionDate` ascending, then by name.
    - **Invitations:** `pendingInvitations` = `findPending(iid, now).size()` (staff invitations, as the members page lists them).
    - **Unread:** `unreadNotifications` = `NotificationService.unreadCount(caller)`.

- [ ] **Step 1: Failing tests.** `HomeIT` (RANDOM_PORT and Testcontainers, the `ClassProgressIT` style, `TODAY` in Africa/Algiers; sessions through `PUT …/sessions/{id}`):
  - **Sections by role:**
    - `teacherGetsTeacherSectionOnly`: `admin` is JSON `null` and `teacher.classCount` is 2.
    - `adminOnlyGetsAdminSectionOnly`.
    - `adminTeacherGetsBoth`.
  - **Today and last session:**
    - `recordedTodayAndLastSession`: class A has a session today → `recordedToday` true. Class B's last session was `TODAY-3` → false, with `lastSessionDate` equal to `TODAY-3`. `recordedTodayCount` is 1.
    - `todayUsesInstitutionTimezone`: an institution in `Pacific/Kiritimati` with a session dated its local today → `recordedToday` true and `today` equals `LocalDate.now(ZoneId.of("Pacific/Kiritimati"))`.
  - **Attendance:**
    - `attendanceExcludesExcusedAndCountsLate`: over 7 days, PRESENT 6, LATE 2, ABSENT 2, EXCUSED 5 → `attendanceRate7d` = `0.8000`.
    - `previousWeekIsDays8To14`: rows on `TODAY-7` and `TODAY-13` land in the previous window; a row on `TODAY-14` lands in neither.
  - **New hizb:**
    - `newHizbCountsThisMonthOnlyAndSkipsBaseline`: a NEW entry over a whole hizb dated this month → `1.0`. A baseline this month adds 0. Re-memorizing the same hizb later this month adds 0.
    - On the 1st of a month, last month's entries are excluded. This is covered by `NewHizbCounterTest`, so the IT does not depend on the date.
  - **Follow-up:**
    - `followUpListsReasonsInPriorityOrder`: one student absent twice → `ABSENT_TWICE`. One with a weak revision → `WEAK_REVISION`. One attending with no NEW entry for 14 days, enrolled 60 days ago → `NO_NEW_MEMORIZATION`. Assert that order and `followUpCount == 3`.
    - `movedStudentJudgedInCurrentClassOnly`: two ABSENT rows in the old class and one PRESENT row in the new class → not `ABSENT_TWICE`. The move was 5 days ago → not `NO_NEW_MEMORIZATION`.
  - **Admin:**
    - `staleClassesSevenDaysOrMore`: last session `TODAY-7` → listed; `TODAY-6` → not listed; never recorded → listed first with a null date.
    - `adminTotals`: `studentCount` ignores inactive students, `classCount` ignores archived classes, `sessionsLast7Days` counts `TODAY-6..TODAY`, and `pendingInvitations` counts staff invitations only (a pending PARENT invitation is not counted).
  - **Empty and unread:**
    - `emptyInstitutionHasNullRates`: a new institution with no sessions → `attendanceRate7d` and the previous rate are JSON `null`, and `newHizbThisMonth` is `0.0`.
    - `unreadCountIncluded`.
  - **Tenancy isolation:**
    - `otherInstitutionsDataNeverCounted`: one user teaches in institutions A and B. Sessions, students and invitations in B never change A's numbers or lists.
    - `nonMember404`; `disabledMember404`;
    - `parentWithoutMembership404`: a linked parent with no membership gets 404, not 403.
    - Add `new Row("GET", "/api/v1/institutions/{iid}/home", null)` to `TenantIsolationIT.ROWS`.
  - **`HomeTimingIT`** (the 300 ms target):
    - **Seed:** one institution, 12 classes of 40 students each (480 students, through the API). The teacher is assigned to 3 classes, which get 30 days of sessions through the API, each student with one NEW entry and mixed attendance. The other 9 classes get 30 days of attendance-only sessions by JDBC batch insert.
    - **Query count:** `teacherHomeQueryCountIndependentOfClassSize`. A teacher with one 5-student class and a teacher with one 40-student class issue the same number of prepared statements (Hibernate `Statistics`, as in `ClassProgressIT.queryCountIndependentOfClassSize`).
    - **Timing:** `homeUnder300ms`. After 2 warm-up calls, take the median of 5 calls of `GET …/home` as the admin-teacher, and assert it is `< 300`. Print every timing.
- [ ] **Step 2: Run** `./gradlew test --tests '*HomeIT' --tests '*HomeTimingIT' --tests '*TenantIsolationIT'`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - `HomeController` calls `access.member(iid)` and passes the `Caller` to `StaffHomeService.home(Caller)` (`@Transactional(readOnly = true)`).
  - Load students per teacher class with `findEnrolledOn`: queries grow with the class count (a few), never the student count. Run one `forStudents` over all of them.
  - **Query note:** every new query filters on `institution_id` plus `class_id` or `student_id`, served by the existing `session_institution_class_date_idx`, `session_student_student_idx`, `quran_entry_student_date_idx` and `student_quran_segment_student_idx`. The one institution-wide date scan is the admin's `countByInstitutionIdAndDateBetween` and `tallyForInstitution`.
  - **Index fallback:** if `homeUnder300ms` fails, run `EXPLAIN ANALYZE` on the slowest statement (log it in the commit message). If it is that scan, add `014-home-indexes.sql` with `create index session_institution_date_idx on session (institution_id, date);`, append it to the master changelog, and add it to `LiquibaseChangelogIT`. No stored summaries.
- [ ] **Step 4:** Run `./gradlew test` (green), then the contract chain (Global Constraints). The app's `flutter analyze` and `flutter test` stay green.
- [ ] **Step 5: Commit** `feat(api): add the institution home summary`.

### Task 6: Backend — the parent home and the membership count, then the client

**Files:**
- Create: `home/domain/ParentHomeService.java`.
- Modify:
  - `home/api/HomeController.java` and `HomeDtos.java`: the parent endpoint.
  - `sessions/infra/SessionStudentRepository`:
    - `List<StudentDate> lastSessionDates(UUID iid, Collection<UUID> studentIds)`;
    - `List<StudentTally> tallyByStudent(UUID iid, Collection<UUID> studentIds, LocalDate from, LocalDate to)`, with the same PRESENT/LATE vs ABSENT counting.
  - `sessions/infra/QuranEntryRepository`: `List<QuranEntry> latestNew(Collection<UUID> studentIds)` (`distinct on (student_id) … where kind = 'NEW' order by student_id, entry_date desc, recorded_at desc, id desc`).
  - `auth/api/MeDto`: add `int membershipCount` (ACTIVE memberships).
  - `auth/domain/MembershipCounter.java`: a new interface `int activeMemberships(UUID userId)`. It is implemented in `tenancy/domain` with `MembershipRepository.countByUserIdAndStatus`, so there is no package cycle, the same pattern as `ChildrenCounter`.
  - `auth/api/MeController`.
- Test: `home/api/ParentHomeIT.java`, `auth/api/MeControllerIT` (a new case).

**Interfaces:**
- Consumes:
  - `MyChildrenService.overview(UUID parentUserId)`, which gives `ChildOverview(student, institution, className, relation, progress)` (active linked students, ordered by first name);
  - `NotificationService.list(userId, null, 3)`, which gives `Page(items, unreadCount)`;
  - `ProgressService.label(inst, student, range)` and `effectiveRiwaya`;
  - `QuranReference.structure(riwaya)`.
- Produces:
  - **`GET /api/v1/me/home`** (`operationId = "getMyHome"`, tag `home`, signed-in only, no institution parameter) → `ParentHomeResponse(List<ChildCardDto> children, List<NotificationDto> latestNotifications, int unreadNotifications)`. It reuses `NotificationDtos.NotificationDto`: make its `from` factory `public`.
    - `ChildCardDto(UUID studentId, String firstName, String lastName, UUID institutionId, String institutionName, @Nullable String className, Riwaya riwaya, BigDecimal hizbMemorized, int hizbTotal, BigDecimal percent, @Nullable LocalDate lastSessionDate, @Nullable LastNewDto lastNew, @Nullable BigDecimal attendanceRate30d)`.
    - `LastNewDto(LocalDate date, String label)`.
  - **Rules:**
    - `hizbTotal = q.divisions(DivisionKind.HIZB).size()` (60).
    - `hizbMemorized = round1(progress.percent() × hizbTotal)`, which is the existing progress value.
    - `attendanceRate30d` is the child's tally for `[today-29, today]` with `today` in **the child's institution's** timezone (null when nothing is countable).
    - `lastSessionDate` is the newest session the child has an attendance row in.
    - `lastNew` is the newest NEW entry, labelled in the student's unit and riwaya.
    - Queries run per institution group, as `overview` does.
  - `MeDto.membershipCount`, which the router uses in Task 9.

- [ ] **Step 1: Failing tests.**
  - `ParentHomeIT`:
    - `childrenAcrossInstitutions`: one parent, children in institutions A and B → two cards with their own institution names, and no institution parameter is needed.
    - `cardNumbers`:
      - `hizbMemorized` = `1.0` after a whole hizb, with `hizbTotal` 60;
      - `lastNew.label` equals the label `getChildHistory` shows for that entry;
      - `lastSessionDate` is the newest session date;
      - `attendanceRate30d`: PRESENT 3, LATE 1, ABSENT 1, EXCUSED 4 → `0.8000`. A row on `TODAY-30` is excluded.
    - `eachChildUsesItsInstitutionTimezone`: a child in a `Pacific/Kiritimati` institution with a row dated its local `today-29` → counted.
    - `latestThreeNotificationsAndUnread`: 5 notifications → 3 items, newest first, `unreadNotifications` 5.
    - `unlinkedOrInactiveChildNotListed`.
    - `noPrivateNoteKeys`: the raw JSON has no `privateNote`.
    - `userWithoutChildrenGetsEmptyList`: 200 with `children: []`.
  - `MeControllerIT.membershipCountCountsActiveMemberships`: active 2 plus disabled 1 → 2.
- [ ] **Step 2: Run** these classes. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4:** Run `./gradlew test` (green), then the contract chain.
  - Update `app/test/core/fake_backend.dart`:
    - `meJson` gains `membershipCount`. The `/auth/me` handler answers `membershipCount: institutions.length` unless a test overrides `me`.
    - Stub `GET /me/home` (children from the existing children fixtures; notifications from the fake's list) and `GET /institutions/{iid}/home` (a configurable `homeJson` map per `iid`).
  - `flutter test` stays green.
- [ ] **Step 5: Commit** `feat(api): add the parent home summary and the membership count`.

### Task 7: Backend — class overview numbers, then the client

**Files:**
- Modify:
  - `progress/domain/ClassProgressService.overview`;
  - `progress/api/ClassProgressDtos.OverviewEntry`;
  - `progress/api/ClassProgressController.entry`;
  - `sessions/infra/SessionStudentRepository`: `List<StudentTally> tallyByStudentInClass(UUID iid, UUID classId, LocalDate from, LocalDate to)`.
- Test: `progress/api/ClassProgressIT` (new cases).

**Interfaces:**
- Consumes: `FollowUpService.evaluate` (Task 5).
- Produces: `OverviewEntry` gains `int presentLast30, int absentLast30, @Nullable FollowUpReason followUp`, appended after `needsRevisionCount`.
  - The counts cover `[today-29, today]` in this class (PRESENT and LATE count as present, ABSENT as absent, EXCUSED in neither).
  - `followUp` uses the same rule as the home.
  - The class page header (Task 10) computes the class's 30-day rate as Σpresent / Σ(present + absent), and the average hizb as the mean of `percent × 60`.

- [ ] **Step 1: Failing tests** in `ClassProgressIT`:
  - `overviewCountsLast30DaysExcludingExcused`: PRESENT 2, LATE 1, ABSENT 1, EXCUSED 2, plus an ABSENT row on `TODAY-30` → `presentLast30` 3, `absentLast30` 1.
  - `overviewFlagsFollowUpLikeHome`: a student absent twice → `followUp == "ABSENT_TWICE"`, the same as `/home`.
  - `queryCountIndependentOfClassSize` keeps passing (no per-student queries were added).
- [ ] **Step 2: Run** `./gradlew test --tests '*ClassProgressIT'`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4:** Run `./gradlew test`, then the contract chain. Add the new fields to the `FakeBackend` overview fixture. `flutter test` stays green.
- [ ] **Step 5: Commit** `feat(api): add 30-day attendance and follow-up to the class overview`.

### Task 8: App — home providers and the three home views

**Files:**
- Create in `app/lib/features/home/`:
  - `data/home_repository.dart`;
  - `domain/home_kind.dart`;
  - `presentation/teacher_home.dart`, `presentation/admin_home.dart`, `presentation/parent_home.dart`;
  - `presentation/my_children_card.dart`;
  - `presentation/record_session_fab.dart`;
  - `presentation/follow_up_page.dart`;
  - `presentation/follow_up_labels.dart`.
- Modify:
  - `features/notifications/data/notifications_repository.dart`: `unreadCount` reads the home response (below). `markRead` and `markAllRead` also invalidate `staffHomeProvider` and `parentHomeProvider`.
  - `features/children/presentation/children_page.dart`: it becomes a thin `Scaffold` (title «أبنائي», back arrow) around `ParentHomeView(showNotifications: false)`. It keeps its existing keys.
  - `app_ar.arb`.
- Test:
  - `app/test/features/home/home_kind_test.dart`;
  - `teacher_home_test.dart`, `admin_home_test.dart`, `parent_home_test.dart`, `follow_up_page_test.dart`;
  - the existing `children_page_test.dart` is kept, with its finders adjusted only.

**Interfaces:**
- Consumes:
  - the generated `HomeApi.getInstitutionHome(iid:)` and `HomeApi.getMyHome()`;
  - `currentInstitutionProvider`, `rolesForProvider(iid)`, `authControllerProvider` (`SignedIn.me.childrenCount`, `me.displayName`);
  - Task 3 components.
- Produces:
  - **Providers:**
    - `@riverpod Future<HomeResponse> staffHome(Ref ref, String iid)`: watches `authControllerProvider` so a user switch refetches.
    - `@riverpod Future<ParentHomeResponse> parentHome(Ref ref)`: watches the user ID, the same way `myChildrenProvider` does.
    - `unreadCount` (existing name, kept for its callers):
      - 0 when signed out;
      - otherwise, with a current institution, `staffHome(iid).unreadNotifications`, else `parentHome.unreadNotifications`.
      - Resume and pull-to-refresh invalidate the home provider it reads. This is the spec's "the unread count comes with the home call".
  - **`home_kind.dart`:**
    - `enum HomeKind { teacher, admin, parent }`.
    - `HomeKind homeKindFor({required Set<Role> roles, required bool hasInstitution})`:
      - teacher when `hasInstitution && roles.contains(Role.TEACHER)`;
      - else admin when `hasInstitution && roles.contains(Role.ADMIN)`;
      - else parent.
    - `final homeKindProvider = Provider<AsyncValue<HomeKind>>`, built from `currentInstitutionProvider` and `currentRolesProvider`.
  - **Views:**
    - `TeacherHomeView({Key? key, required String iid, required HomeResponse home})`:
      - **Header:** «{weekday} {d} {month} · {institutionName}» from `home.today`, then «مرحبًا، {displayName}».
      - **KPI grid** (2×2):
        - `countOf(recordedTodayCount, classCount)`, labelled «حصص مسجّلة اليوم», highlighted;
        - «الحضور (7 أيام)»: `formatPercent(rate, decimals: 0)`, or `noValue` when null. The delta is `rate − previous` in whole points with ▲/▼, hidden when either is null;
        - «أحزاب جديدة (الشهر)»: `formatHizb(newHizbThisMonth)`;
        - «يحتاجون متابعة»: `followUpCount`.
      - **«حلقاتي»** rows: name, «{n} طالبًا · آخر حصة {formatRelativeDate}» and a pill:
        - `recordedToday` → ok «تمّ اليوم»;
        - `lastSessionDate == null` → muted «لا حصص بعد»;
        - else warn «لم تُسجَّل اليوم».
        - Tap → `push('/i/$iid/classes/$classId')`.
      - **«يحتاجون متابعة»:** the first 5 `followUp` rows (name, the reason sentence, the reason pill). «عرض الكل» (key `followUpSeeAll`, shown when `followUpCount > 5`) → `push('/i/$iid/follow-up')`. A row tap → `push('/i/$iid/students/$studentId')`.
      - The admin summary card when `home.admin != null`: `AdminHomeView(compact: true)`.
      - `MyChildrenCard` when `me.childrenCount > 0`.
      - **Empty state** when `classCount == 0`: «لا حلقات مسندة إليك بعد» (key `teacherNoClasses`).
    - `AdminHomeView({Key? key, required String iid, required AdminHome admin, bool compact = false})`:
      - KPIs: «الطلاب», «الحلقات», «حصص هذا الأسبوع», «الحضور (7 أيام)»;
      - stale classes: pill bad «لا حصص منذ {n} أيام», or «لا حصص بعد»; tap → the class page;
      - the pending-invitations row «{n} دعوة لم تُقبل بعد» (key `pendingInvitationsRow`) → `push('/i/$iid/members')`, hidden at 0;
      - `compact` shows the four KPIs and the two rows' counts in one card.
    - `ParentHomeView({Key? key, required ParentHomeResponse data, bool showNotifications = true})`:
      - one card per child (key `childCard-$studentId`):
        - avatar, name, «{className} · {riwaya label}»;
        - «الحفظ» `hizbOfTotal(formatHizb(hizbMemorized), hizbTotal)` with an `AppProgressBar(percent)`;
        - «آخر حصة» relative date, «آخر حفظ» `lastNew.label` in `quranTextStyle`, «الحضور» 30-day percent or «—»;
        - tap → `go('/children/$studentId')`.
      - **«آخر الإشعارات»:** the 3 items, then «عرض الكل» → `go('/notifications')`.
      - **Empty state** «لا يوجد أبناء مرتبطون بحسابك» with the explanation that a teacher links them (key `noChildren`).
    - `MyChildrenCard({Key? key, required List<ChildCardDto> children})`: «أبنائي» with one compact row per child (name plus `hizbOfTotal`). Tap → the child page; header action → `push('/children')`.
    - `RecordSessionFab({Key? key, required String iid, required List<HomeClassDto> classes})`, extended FAB «تسجيل حصة» (key `recordFab`):
      - shown only when `classes` is non-empty;
      - one class → `push('/i/$iid/classes/$cid/record')`;
      - several → a bottom sheet listing them (keys `recordPick-$classId`).
    - `FollowUpPage({Key? key, required String iid})`: the full `followUp` list from `staffHomeProvider(iid)`, as a detail screen.
    - `follow_up_labels.dart`: `String followUpSentence(FollowUpReason r, AppLocalizations l)` and `({String label, PillTone tone}) followUpPill(FollowUpReason r, AppLocalizations l)`:

      | Reason | Sentence | Pill |
      |---|---|---|
      | `ABSENT_TWICE` | «غائب آخر حصتين» | bad «غياب» |
      | `WEAK_REVISION` | «مراجعة ضعيفة تحتاج إعادة» | warn «مراجعة» |
      | `NO_NEW_MEMORIZATION` | «لا حفظ جديد منذ 14 يومًا» | warn «حفظ» |

  - **States:** every view uses `SkeletonList` while loading and `ErrorState` (retry invalidates its provider) on error.

- [ ] **Step 1: Failing tests.**
  - `home_kind_test.dart`:
    - `teacherRoleGivesTeacherHome`: `{TEACHER}` with an institution → teacher.
    - `adminTeacherGivesTeacherHome`: `{ADMIN, TEACHER}` → teacher.
    - `adminOnlyGivesAdminHome`.
    - `noInstitutionGivesParentHome`: `{}` with no institution → parent.
  - `teacher_home_test.dart`:
    - `kpisShowSpecValues`: fixture `recordedTodayCount 1`, `classCount 3`, rate `0.91`, previous `0.87`, `newHizbThisMonth 24.0`, `followUpCount 3` → finds «1 من 3», «91٪», «▲ 4٪», «24», «3».
    - `nullRatesShowDash`: rate null → «—» and no delta.
    - `classRowStates`: one row per pill rule above, by key `homeClass-$classId`.
    - `followUpShowsFiveAndSeeAll`: 7 flagged → 5 rows, then «عرض الكل» opens `/i/i1/follow-up`, which lists 7.
    - `followUpReasonSentences`: one per reason, exact sentences from the table.
    - `fabOnlyWithClasses`: zero classes → no `recordFab`; one class → a tap goes to `/i/i1/classes/c1/record`; two classes → the sheet lists both.
    - `teacherWithoutClassesSeesEmptyState`.
    - `adminTeacherSeesAdminCard`.
    - `teacherParentSeesChildrenCard`: `childrenCount 1` → `MyChildrenCard` lists the child.
    - `teacherHomeFitsAt360WithLongNames`: a 30-letter name, 128 students, 360×640 → no exception.
    - `switchingInstitutionReloadsHome`: `currentInstitution` changes i1 → i2. The fake's i2 numbers show, and i1's never render in between (no frame finds i1's `institutionName`).
  - `admin_home_test.dart`:
    - `adminKpis`: «128», «9», «31», «88٪».
    - `staleClassOpensClass`.
    - `pendingRowOpensMembers`.
    - `noRecordFabForAdminWhoTeachesNothing`.
  - `parent_home_test.dart`:
    - `cardShowsHizbOfTotal`: `hizbMemorized 37.0`, `hizbTotal 60` → finds «37 من 60 حزبًا», and no text contains `/`.
    - `cardShowsLastSessionLastNewAttendance`: `lastNew.label` is rendered with `fontFamily == 'AmiriQuran'`.
    - `latestThreeNotificationsAndSeeAll`.
    - `noChildrenEmptyState`.
    - `userSwitchNeverShowsPreviousHome`: sign out as A, sign in as B → B's children only, and A's name is never found after the switch.
  - `children_page_test.dart`: the existing assertions keep passing against the new view (finders updated only).
- [ ] **Step 2: Run** `flutter test test/features/home test/features/children test/features/notifications`. Expected: FAIL.
- [ ] **Step 3: Implement.** Run `dart run build_runner build -d`.
- [ ] **Step 4:** `flutter analyze` and `flutter test`.
- [ ] **Step 5: Commit** `feat(app): add the teacher, admin and parent home views`.

### Task 9: App — navigation shell, `/` as the home, the More tab

**Files:**
- Create:
  - `app/lib/core/shell/app_shell.dart`;
  - `app/lib/core/shell/shell_tabs.dart`;
  - `app/lib/features/home/presentation/home_page.dart`;
  - `app/lib/features/more/presentation/more_page.dart`.
- Modify:
  - `app/lib/core/router.dart`;
  - `features/institutions/presentation/institutions_page.dart`: selecting an institution goes to `/` instead of `/i/$id/classes`;
  - `features/notifications/presentation/notifications_bell.dart` and `test/features/notifications/notifications_bell_test.dart`: deleted, and the bell is removed from the app bars, since the tab badge replaces it. Every assertion of the bell test is ported to `app_shell_test.dart` (the count, the `99+` cap, the semantics label, the refresh on resume, and the user switch);
  - `app_ar.arb`.
- Test:
  - `app/test/core/shell/shell_tabs_test.dart`, `app_shell_test.dart`;
  - `test/core/router_test.dart` (new cases plus the listed landing updates);
  - `test/features/more/more_page_test.dart`;
  - `test/features/institutions/institutions_page_test.dart` (the landing update).

**Interfaces:**
- Consumes: `homeKindProvider`, `staffHomeProvider`, `parentHomeProvider`, `unreadCountProvider`, `MeDto.membershipCount`, `confirmLogout`, `BrandSplash`.
- Produces:
  - **Tabs:**
    - `enum ShellTab { home, classes, members, notifications, more }`, in this fixed order.
    - Labels: «الرئيسية», «الحلقات», «الأعضاء», «الإشعارات», «المزيد». Icons: `home_outlined`, `menu_book_outlined`, `group_outlined`, `notifications_outlined`, `menu`.
    - `List<ShellTab> tabsFor({required Set<Role> roles, required bool hasInstitution})`:
      - `home` always;
      - `classes` if `hasInstitution` and the roles include TEACHER or ADMIN;
      - `members` if `hasInstitution` and ADMIN;
      - then `notifications` and `more` always.
      - The result is the union in fixed order, at most 5.
    - `String tabLocation(ShellTab t, String? iid)`: `/`, `/i/$iid/classes`, `/i/$iid/members`, `/notifications`, `/more`.
  - **`AppShell({Key? key, required StatefulNavigationShell navigationShell})`:**
    - a `NavigationBar` with the visible tabs only (keys `tab-home`, `tab-classes`, `tab-members`, `tab-notifications`, `tab-more`);
    - the notifications destination has a `Badge` with `unreadCount`, capped «99+» (key `unreadBadge`), and the semantics label «الإشعارات، {n} غير مقروءة»;
    - a tap calls `context.go(tabLocation(tab, iid))`;
    - while the auth state is not `SignedIn`, it renders only its child, with no bar.
  - **Router:**
    - One `StatefulShellRoute.indexedStack(builder: (c, s, shell) => AppShell(navigationShell: shell))` with branches:
      1. `/` → `HomePage`;
      2. `/i/:iid/classes` → `ClassesPage`;
      3. `/i/:iid/members` → `MembersPage`;
      4. `/notifications` → `NotificationsPage`;
      5. `/more` → `MorePage`.
    - Every other route stays top-level with its current path, so it is outside the shell and the bar is hidden. That covers class, record, overview, student, student edit/new, parents, settings, `/children` and `/children/:sid`, `/institutions`, `/institutions/new`, the auth pages, and the new `/i/:iid/follow-up` (`FollowUpPage`).
    - Detail screens are opened with `push` from tabs, so back returns to the tab.
  - **`HomePage`:**
    - while restoring → `BrandSplash`;
    - otherwise it switches on `homeKindProvider`: `TeacherHomeView` / `AdminHomeView` from `staffHomeProvider(iid)`, or `ParentHomeView` from `parentHomeProvider`;
    - the scaffold carries `RecordSessionFab` for the teacher kind.
  - **`MorePage`** rows:
    - the current institution's name → `push('/institutions')` (key `moreInstitutions`);
    - «أبنائي» when the user has an institution and `childrenCount > 0` (key `moreChildren`) → `push('/children')`;
    - «الإعدادات» for admins (key `moreSettings`) → `push('/i/$iid/settings')`;
    - «تسجيل الخروج» (key `moreLogout`) → `confirmLogout`.
    - The existing app-bar menus keep their items, since their tests assert them.
  - **Redirect changes** (everything else in `_redirect` is unchanged: loading, `Offline`, signed-out, the public paths, `_isSafeFrom`):

    ```dart
    if (path == '/') {
      if (_isSafeFrom(from)) return from;
      final iid = ref.read(currentInstitutionProvider);
      if (iid != null) return null;                          // staff home
      if (me.membershipCount > 0) return '/institutions';    // picker, then home
      if (me.childrenCount > 0) return null;                 // pure parent: parent home
      return '/institutions';                                // nothing yet: create or join
    }
    if (path == '/login' || path == '/register' || path == '/forgot' || path == '/offline') {
      if (_isSafeFrom(from)) return from;
      final iid = ref.read(currentInstitutionProvider);
      // M6 rule kept: an offline cold start resumes the stored institution's classes.
      if (path == '/offline' && from == '/') return iid == null ? '/' : '/i/$iid/classes';
      return '/';
    }
    ```

    Remove `_Placeholder` and `noInstitutionHome`.
  - **Existing assertions that change** (spec: `/` becomes the home):
    - `router_test` `parentOnlyUserLandsOnChildren` → `parentOnlyUserLandsOnParentHome` (expects `/` and finds `ParentHomeView`);
    - `a parent who signs in lands on /children` → lands on `/`;
    - `a stored institution still wins over the children` → `/` showing `TeacherHomeView` with `MyChildrenCard`;
    - `signed in on /login goes to from when safe, else /institutions` → «else `/` then the picker» (with memberships and no stored institution, `/institutions`);
    - `institutions_page_test` `selectingOpensClasses` → `selectingOpensHome` (expects `/`).
    - Nothing else changes.

- [ ] **Step 1: Failing tests.**
  - `shell_tabs_test.dart`:

    ```dart
    expect(tabsFor(roles: {Role.TEACHER}, hasInstitution: true),
        [ShellTab.home, ShellTab.classes, ShellTab.notifications, ShellTab.more]);
    expect(tabsFor(roles: {}, hasInstitution: false),
        [ShellTab.home, ShellTab.notifications, ShellTab.more]);
    expect(tabsFor(roles: {Role.ADMIN}, hasInstitution: true),
        [ShellTab.home, ShellTab.classes, ShellTab.members, ShellTab.notifications, ShellTab.more]);
    expect(tabsFor(roles: {Role.ADMIN, Role.TEACHER}, hasInstitution: true),
        [ShellTab.home, ShellTab.classes, ShellTab.members, ShellTab.notifications, ShellTab.more]);
    ```

    Plus `labelsAreSpecLabels` (the five Arabic labels above) and `neverMoreThanFive`.
  - `router_test.dart` (new):
    - `pureParentHomeIsParentHome`;
    - `memberWithoutChosenInstitutionGoesToPicker` (`membershipCount 1`, no stored institution → `/institutions`; choosing → `/`);
    - `teacherWithInstitutionSeesTeacherHome`;
    - `adminOnlySeesAdminHome`;
    - `noMembershipNoChildrenGoesToInstitutions`;
    - `fromIsStillFollowedAfterLogin`;
    - `restoringShowsBrandSplashWithoutBar`;
    - `homeHasBottomBarDetailDoesNot`: the class page, record page and `/children/s1` have no `NavigationBar`, while `/`, `/notifications` and `/more` have one;
    - `backFromClassReturnsToClassesTab`;
    - `followUpRouteResolves`;
    - `offlineColdStartStillResumesClasses` (the existing M6 test stays green).
  - `app_shell_test.dart`:
    - `teacherSeesFourTabs`, `parentSeesThreeTabs`, `adminSeesFiveTabsIncludingNotifications`;
    - `unreadBadgeShowsCountAndCaps99`, `unreadBadgeSemanticsLabel`, `resumeRefreshesBadge`, `userSwitchResetsBadge` (ported from the bell test; the counts now come from the fake's home endpoints);
    - `tabTapNavigates`.
  - `more_page_test.dart`:
    - `moreHasSwitcherSettingsLogout` (settings for admins only);
    - `childrenRowOnlyForParentsWithInstitution`;
    - `logoutAsksFirst`.
- [ ] **Step 2: Run** `flutter test test/core test/features/more test/features/institutions`. Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4:** `flutter analyze` and `flutter test`. Every existing test is green; only the five listed assertions changed.
- [ ] **Step 5: Commit** `feat(app): add the role navigation bar and make / the home`.

### Task 10: App — record session, student progress, class (as in `screens.html`)

**Files:**
- Modify:
  - `features/recording/presentation/record_session_page.dart` and `student_row.dart`;
  - `features/recording/domain/recording_draft.dart`: add `doneCount`;
  - `features/progress/presentation/student_progress_page.dart`, `progress_view.dart`, `hizb_map.dart`, `history_timeline.dart`, `rating_pill.dart`, `class_overview_page.dart`;
  - `features/roster/presentation/class_page.dart`;
  - `features/progress/data/progress_repository.dart`: add `classSessionsProvider`;
  - `app_ar.arb`.
- Test:
  - `test/features/recording/record_session_page_test.dart` and `recording_draft_test.dart` (new cases);
  - `test/features/progress/student_progress_page_test.dart` and `class_overview_page_test.dart`;
  - `test/features/roster/classes_page_test.dart` and the class page cases.

**Interfaces:**
- Consumes:
  - Task 3 components;
  - Task 7's `OverviewEntry.presentLast30` / `absentLast30` / `followUp`;
  - the existing `listSessions(iid, classId, from, to)`.
- Produces:
  - **`SessionDraft.doneCount`:** a student is done when
    - their attendance is `absent` or `excused`; or
    - the subject is GENERAL; or
    - they have at least one rated entry.
  - **`enum RecordFilter { all, pending, absent }`:** local UI state with chips «الكل {n}», «لم يُسجَّل {n}», «غائبون {n}» (keys `filter-all`, `filter-pending`, `filter-absent`).
  - **The record page:**
    - The header subtitle is «{className} · اليوم», or the date when it is not today.
    - Rows are `AppListRow` cards. The suggested range shows as «مقترح: {label}» in `quranTextStyle`. The attendance control keeps its key `attendance-$sid`, the same number of taps, and targets of at least 48.
    - Save moves from the app bar to `StickyActionBar(label: l.saveWithCount(doneCount, total), buttonKey: const Key('recordSave'))`, with `saveWithCount: "حفظ الحصة · {done} من {total}"`.
  - **The student page:**
    - a big `hizbOfTotal(formatHizb(percent × hizbs.length), hizbs.length)` with «الحفظ الكلي»;
    - the 60-hizb map with a legend (محفوظ / يحتاج مراجعة / لم يُحفظ) in `ok` / `warnStrong` / `surfaceMuted`;
    - «آخر الحصص» with ranges in Amiri Quran and `RatingPill` as a `StatusPill`-shaped pill in the level color;
    - parents see the same through `ProgressView`.
  - **The class page:**
    - **Header:** two `KpiCard`s:
      - «متوسط الحفظ» `formatHizb(mean(percent × 60))` with «حزبًا»;
      - «الحضور (30 يومًا)» Σ`presentLast30` / Σ(`presentLast30` + `absentLast30`), or «—».
    - **Tabs** «الطلاب» · «الحصص»:
      - Students are ranked by percent, each row with an `AppProgressBar` and the hizb count, or a warn pill «متابعة» when `followUp != null`. The existing tiles, menus and keys stay.
      - Sessions come from `classSessionsProvider(iid, cid)` (`listSessions` with `from = today-29`), newest first: date, subject, «{present} حاضر».
    - **FAB** «تسجيل حصة», shown when the user may record (the existing rule).
    - The mockup's «الأولياء» tab is left out: there is no per-class parents data, and spec §4 allows no new features. Parents stay reachable per student.

- [ ] **Step 1: Failing tests.**
  - `recording_draft_test`:
    - `doneCountRules`: absent → done; present without a rated entry on QURAN → not done; with a rated NEW entry → done; GENERAL subject → all done.
  - `record_session_page_test`:
    - `stickySaveShowsDoneOfTotal`: finds «حفظ الحصة · 5 من 14» after rating 5 of 14.
    - `saveBarVisibleWithoutScrollingFor40Students`: the `recordSave` rect is inside the viewport.
    - `attendanceTargetsAtLeast48`.
    - `filterPendingHidesDone`.
    - `recordingTapsUnchanged`: marking absent is still one tap on `attendance-$sid` (the existing tap sequences pass unchanged).
    - Every existing test passes with the same assertions.
  - `student_progress_page_test`:
    - `bigHizbNumber`: percent 0.6167 and 60 hizbs → «37 من 60 حزبًا».
    - `mapLegendColorsFromTokens`.
    - `surahLabelsUseQuranFont`.
  - Class page:
    - `classHeaderAverageAndAttendance`: entries with percents 0.6, 0.4 and present/absent 9/1, 7/3 → «30» and «80٪».
    - `nullAttendanceShowsDash`.
    - `followUpStudentShowsPill`.
    - `sessionsTabListsLast30Days`.
    - The existing roster keys still work.
- [ ] **Step 2: Run** the listed test files. Expected: FAIL.
- [ ] **Step 3: Implement.** No hard-coded colors or radii.
- [ ] **Step 4:** `flutter analyze` and `flutter test`.
- [ ] **Step 5: Commit** `feat(app): restyle recording, student progress and class screens`.

### Task 11: App — restyle auth and institutions screens

**Files:**
- Modify:
  - `features/auth/presentation/auth_scaffold.dart`: `BrandLockup` on a soft teal header band, then the card form;
  - in `features/auth/presentation/`: `login_page.dart`, `register_page.dart`, `forgot_password_page.dart`, `reset_password_page.dart`, `verify_email_page.dart`, `accept_invitation_page.dart`, `offline_page.dart`, `google_button.dart`, `password_field.dart`;
  - in `features/institutions/presentation/`: `institutions_page.dart`, `create_institution_page.dart`, `institution_form.dart`, `members_page.dart`, `settings_page.dart`, `admin_gate.dart`;
  - `core/ui/submit_button.dart`: themed sizes only.
- Test: the existing tests under `test/features/auth` and `test/features/institutions`, plus the new cases below.

**Interfaces:**
- Consumes: Tasks 1–3.
- Produces: no new public API. Each page uses the following:
  - **Auth pages:** inputs and buttons from the theme. The offline page is an `EmptyState`-style card with the existing retry and sign-out keys.
  - **Institutions list:** `AppListRow` with the kind and the role pills; the empty state has «إنشاء مؤسسة»; `SkeletonList` while loading; the «أبنائي» card restyled.
  - **Members:** «الأعضاء» and «دعوات معلّقة» `SectionHeader`s, role and status pills.
  - **Settings and create:** grouped form cards.
  - **`AdminGate`:** `SkeletonList` while loading, and `ErrorState`.

- [ ] **Step 1: Failing tests:**
  - `loginShowsLogoLockup` (finds `BrandLockup` and «لحلقات تحفيظ القرآن»);
  - `institutionsLoadingShowsSkeleton`;
  - `membersPendingSectionHeader`;
  - `offlinePageKeepsRetryAndSignOut`.
- [ ] **Step 2: Run** `flutter test test/features/auth test/features/institutions`. Expected: the new tests FAIL.
- [ ] **Step 3: Implement**, keeping every existing key and string.
- [ ] **Step 4:** `flutter analyze` and `flutter test`.
- [ ] **Step 5: Commit** `feat(app): restyle the auth and institution screens`.

### Task 12: App — restyle roster, parents, children, notifications; states everywhere

**Files:**
- Modify:
  - in `features/roster/presentation/`: `classes_page.dart`, `student_form_page.dart`, `baseline_sheet.dart`, `move_class_sheet.dart`;
  - in `features/parents/presentation/`: `student_parents_page.dart`, `add_parent_sheet.dart`;
  - in `features/children/presentation/`: `child_page.dart`;
  - in `features/notifications/presentation/`: `notifications_page.dart`;
  - `core/outbox/outbox_badge.dart` (the offline banner and outbox badge are restyled only, with unchanged behavior);
  - `core/quran/range_picker.dart` (restyle only).
- Create: `app/test/core/design_system_guard_test.dart`.
- Test: the existing feature tests, plus the new cases below.

**Interfaces:**
- Consumes: Tasks 1–3.
- Produces: no new public API.
  - **Empty states** with the next action:
    - no classes → «إنشاء حلقة» (admin) or «لا حلقات بعد» (teacher);
    - no students → «إضافة طالب»;
    - no sessions (class sessions tab) → «تسجيل حصة»;
    - no children → the explanation (Task 8);
    - no notifications → «لا إشعارات بعد».
  - **Loading:** every list shows `SkeletonList` instead of a bare `CircularProgressIndicator`.
  - **Errors:** every error is an `ErrorState` with retry.

- [ ] **Step 1: Failing tests.**
  - `design_system_guard_test.dart` (the "inconsistent" anti-goal guard):
    - `noHardCodedColorsInFeatures`: no file under `lib/features/` matches `RegExp(r'Color\(0x|Colors\.(?!transparent\b)')`.
    - `noRawRadiiInFeatures`: no match for `RegExp(r'BorderRadius\.circular\(\d')`.
    - `noBareSpinnerForLists`: no match for `RegExp(r'Center\(child: CircularProgressIndicator')` under `lib/features/` (a button's busy spinner is allowed).
  - Feature cases:
    - `classesEmptyStateOffersCreate`;
    - `classesLoadingShowsSkeleton`;
    - `parentsEmptyStateText` (the existing «لا يوجد أولياء أمور مرتبطون» still found);
    - `notificationsEmptyState`;
    - `childPageRestyledKeepsNoEditActions` (the existing `childPageHasNoEditActions` still passes).
- [ ] **Step 2: Run** `flutter test test/core/design_system_guard_test.dart test/features`. Expected: the guard FAILS, listing the offending files.
- [ ] **Step 3: Implement** until the guard passes. Rating colors from the API (`Color(int.parse(...))`) are data, not hard-coded, and stay.
- [ ] **Step 4:** `flutter analyze` and `flutter test`. Also check that `flutter build web` succeeds.
- [ ] **Step 5: Commit** `feat(app): restyle the remaining screens with empty, loading and error states`.

### Task 13: Visual check on a phone and the web, deploy notes (controller)

**Files:**
- Create: `docs/m7-visual-check.md`, a checklist with one line per screen and role.
- Modify:
  - `app/README.md`: brand assets, the design system rules, and where the tokens live;
  - the root `README.md`: Milestone 7 done, and the old milestone 7 renamed milestone 8.

- [ ] **Step 1: Release APK on a phone.** Build with `tools/prepare-firebase.sh` and the `env/firebase.*.json` dart-defines, as in `app/README.md`. Check:
  - the adaptive icon, including the themed (monochrome) icon on Android 13+;
  - the teal splash;
  - the login lockup;
  - for each role (teacher, admin, parent, teacher+parent): the home, tabs, More and the detail screens without the bar;
  - recording a 14-student session one-handed: the sticky save shows «حفظ الحصة · n من 14», and the taps are the same as before;
  - no reversed numbers anywhere, and Quranic text in Amiri Quran.
- [ ] **Step 2: Web.** Run `flutter build web` and serve it. Check:
  - the splash with the name;
  - the favicon and the install prompt's icon with the teal theme color;
  - the same role walk-through at 360 px and desktop widths.
- [ ] **Step 3: Timing on real data shape.** Read the `HomeTimingIT` output from CI. After deploy, read `/home` latency from the existing Grafana/Loki request logs and record the p50 in `docs/m7-visual-check.md`.
- [ ] **Step 4: Deploy** with the existing runbooks: flowise-api `docs/DEPLOY.md` section "schoolfollowup" and this repo's `deploy/README.md`. The release is cut by tag `vX.Y.Z` (one version for everything, `release.yml`). Run each server step only after the user says go for that step.
- [ ] **Step 5: Commit** `docs: Milestone 7 visual check and design system notes`.
