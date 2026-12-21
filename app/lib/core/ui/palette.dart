import 'package:flutter/material.dart';

/// The colors of one theme, by role. The values are those of
/// `docs/design/night-day/tokens.json` (a test compares them). Text on its
/// ground is >= 4.5:1, control borders and icons >= 3:1.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.page,
    required this.card,
    required this.cardSoft,
    required this.line,
    required this.controlLine,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.headerFrom,
    required this.headerTo,
    required this.onHeader,
    required this.onHeaderSoft,
    required this.headerLine,
    required this.ok,
    required this.okSoft,
    required this.warn,
    required this.warnSoft,
    required this.bad,
    required this.badSoft,
    required this.catGold,
    required this.catGreen,
    required this.catSky,
    required this.catRose,
    required this.catViolet,
    required this.onCat,
    required this.avatar,
    required this.onAvatar,
    required this.warnStrong,
    required this.gold,
    required this.borderStrong,
    required this.brand,
  });

  static const night = AppPalette(
    page: Color(0xFF0F172A),
    card: Color(0xFF1E293B),
    cardSoft: Color(0xFF273449),
    line: Color(0xFF334155),
    controlLine: Color(0xFF64748B),
    ink: Color(0xFFF8FAFC),
    inkSoft: Color(0xFFCBD5E1),
    inkMuted: Color(0xFF94A3B8),
    accent: Color(0xFF2DD4BF),
    onAccent: Color(0xFF0F172A),
    accentSoft: Color(0xFF134E4A),
    onAccentSoft: Color(0xFF99F6E4),
    headerFrom: Color(0xFF115E59),
    headerTo: Color(0xFF1E293B),
    onHeader: Color(0xFFFFFFFF),
    onHeaderSoft: Color(0xFFCBD5E1),
    headerLine: Color(0xFF5B8A8E),
    ok: Color(0xFF86EFAC),
    okSoft: Color(0xFF14392A),
    warn: Color(0xFFFCD34D),
    warnSoft: Color(0xFF3F3216),
    bad: Color(0xFFFCA5A5),
    badSoft: Color(0xFF4A2330),
    catGold: Color(0xFFF6BD60),
    catGreen: Color(0xFF7BC67E),
    catSky: Color(0xFF7DB7F5),
    catRose: Color(0xFFF28CA0),
    catViolet: Color(0xFFB99AE6),
    onCat: Color(0xFF0F172A),
    avatar: Color(0xFF5EEAD4),
    onAvatar: Color(0xFF134E4A),
    warnStrong: Color(0xFFFB923C),
    gold: Color(0xFFF59E0B),
    borderStrong: Color(0xFF7C8CA3),
    brand: Color(0xFF0D9488),
  );

  static const day = AppPalette(
    page: Color(0xFFF8FAFC),
    card: Color(0xFFFFFFFF),
    cardSoft: Color(0xFFF1F5F9),
    line: Color(0xFFE2E8F0),
    controlLine: Color(0xFF64748B),
    ink: Color(0xFF0F172A),
    inkSoft: Color(0xFF475569),
    inkMuted: Color(0xFF64748B),
    accent: Color(0xFF0F766E),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFCCFBF1),
    onAccentSoft: Color(0xFF115E59),
    headerFrom: Color(0xFF0F766E),
    headerTo: Color(0xFF134E4A),
    onHeader: Color(0xFFFFFFFF),
    onHeaderSoft: Color(0xFFCCFBF1),
    headerLine: Color(0xFF5EA8A0),
    ok: Color(0xFF166534),
    okSoft: Color(0xFFDCFCE7),
    warn: Color(0xFF92400E),
    warnSoft: Color(0xFFFEF3C7),
    bad: Color(0xFFB91C1C),
    badSoft: Color(0xFFFEE2E2),
    catGold: Color(0xFFF6BD60),
    catGreen: Color(0xFF7BC67E),
    catSky: Color(0xFF7DB7F5),
    catRose: Color(0xFFF28CA0),
    catViolet: Color(0xFFB99AE6),
    onCat: Color(0xFF0F172A),
    avatar: Color(0xFFCCFBF1),
    onAvatar: Color(0xFF115E59),
    warnStrong: Color(0xFFB45309),
    gold: Color(0xFFC96B04),
    borderStrong: Color(0xFF64748B),
    brand: Color(0xFF0D9488),
  );

  /// Screen background.
  final Color page;

  /// Cards, rows and the bottom bar, on page.
  final Color card;

  /// Pressed rows and inset boxes, on card.
  final Color cardSoft;

  /// Hairline between rows of one card. Decorative only.
  final Color line;

  /// Borders of inputs and outlined buttons, 3:1 on card.
  final Color controlLine;

  /// Titles and values, on page and card.
  final Color ink;

  /// Second lines, dates and labels, on page and card.
  final Color inkSoft;

  /// Inactive tabs and chevrons, on card.
  final Color inkMuted;

  /// The one interactive colour: active tab, links, progress, primary button.
  final Color accent;

  /// Text and icons on accent.
  final Color onAccent;

  /// Hint bubbles and selected chips.
  final Color accentSoft;

  /// Text on accent-soft.
  final Color onAccentSoft;

  /// Start of the home header gradient.
  final Color headerFrom;

  /// End of the home header gradient.
  final Color headerTo;

  /// Text and icons on the home header.
  final Color onHeader;

  /// Second lines on the home header.
  final Color onHeaderSoft;

  /// Circle outlines and the dashed rule on the header.
  final Color headerLine;

  /// Done, present. Text on ok-soft.
  final Color ok;

  /// Ground of an ok pill.
  final Color okSoft;

  /// Not recorded, follow-up. Text on warn-soft.
  final Color warn;

  /// Ground of a warn pill.
  final Color warnSoft;

  /// Absent, errors. Text on bad-soft and card.
  final Color bad;

  /// Ground of a bad pill.
  final Color badSoft;

  /// Icon disc: revision.
  final Color catGold;

  /// Icon disc: attendance.
  final Color catGreen;

  /// Icon disc: classes.
  final Color catSky;

  /// Icon disc: parents.
  final Color catRose;

  /// Icon disc: reports.
  final Color catViolet;

  /// Icon on any cat disc.
  final Color onCat;

  /// Initials disc.
  final Color avatar;

  /// Initials on avatar.
  final Color onAvatar;

  /// Hizb needing revision, the private-note icon and a follow-up student's bar, on page, card and card-soft. Not small text.
  final Color warnStrong;

  /// Second progress bar, beside its value in text. 3:1 on page, card,
  /// card-soft and the bar's track.
  final Color gold;

  /// Outline of switches and segmented buttons and the thumb of an off switch, 3:1 on page, card and card-soft.
  final Color borderStrong;

  /// The logo's teal: splash ground, white mark on it.
  final Color brand;

  /// Light text on dark grounds. For what no role covers.
  bool get isNight => ink.computeLuminance() > card.computeLuminance();

  /// The outline of a card: by night its ground alone sets it apart.
  BorderSide get cardSide => isNight ? BorderSide.none : BorderSide(color: line);

  /// The ground of menus, which open over cards as well as over the page.
  Color get menu => isNight ? cardSoft : page;

  /// The ground of dropdown lists.
  Color get dropdown => isNight ? cardSoft : card;

  /// Text and icons on any opaque [fill], such as a rating level's own color
  /// or a hizb cell: the more readable of the palette's light and dark text;
  /// pure black when neither reaches 4.5:1 and black reads better.
  Color onFill(Color fill) {
    final (light, dark) = isNight ? (ink, onAccent) : (onAccent, ink);
    final pick = contrastRatio(light, fill) >= contrastRatio(dark, fill) ? light : dark;
    const black = Color(0xFF000000);
    if (contrastRatio(pick, fill) >= 4.5 || contrastRatio(black, fill) <= contrastRatio(pick, fill)) return pick;
    return black;
  }

  /// [color] as an outline on a card, 3:1 in its own hue: by night a dark
  /// one is lightened, by day a light one darkened, until it shows.
  Color outlineOf(Color color) {
    final toward = isNight ? ink : const Color(0xFF000000);
    var seen = color;
    for (var t = 0.1; contrastRatio(seen, card) < 3 && t <= 1; t += 0.1) {
      seen = Color.lerp(color, toward, t)!;
    }
    return seen;
  }

  @override
  AppPalette copyWith({
    Color? page,
    Color? card,
    Color? cardSoft,
    Color? line,
    Color? controlLine,
    Color? ink,
    Color? inkSoft,
    Color? inkMuted,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? onAccentSoft,
    Color? headerFrom,
    Color? headerTo,
    Color? onHeader,
    Color? onHeaderSoft,
    Color? headerLine,
    Color? ok,
    Color? okSoft,
    Color? warn,
    Color? warnSoft,
    Color? bad,
    Color? badSoft,
    Color? catGold,
    Color? catGreen,
    Color? catSky,
    Color? catRose,
    Color? catViolet,
    Color? onCat,
    Color? avatar,
    Color? onAvatar,
    Color? warnStrong,
    Color? gold,
    Color? borderStrong,
    Color? brand,
  }) => AppPalette(
    page: page ?? this.page,
    card: card ?? this.card,
    cardSoft: cardSoft ?? this.cardSoft,
    line: line ?? this.line,
    controlLine: controlLine ?? this.controlLine,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    inkMuted: inkMuted ?? this.inkMuted,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentSoft: accentSoft ?? this.accentSoft,
    onAccentSoft: onAccentSoft ?? this.onAccentSoft,
    headerFrom: headerFrom ?? this.headerFrom,
    headerTo: headerTo ?? this.headerTo,
    onHeader: onHeader ?? this.onHeader,
    onHeaderSoft: onHeaderSoft ?? this.onHeaderSoft,
    headerLine: headerLine ?? this.headerLine,
    ok: ok ?? this.ok,
    okSoft: okSoft ?? this.okSoft,
    warn: warn ?? this.warn,
    warnSoft: warnSoft ?? this.warnSoft,
    bad: bad ?? this.bad,
    badSoft: badSoft ?? this.badSoft,
    catGold: catGold ?? this.catGold,
    catGreen: catGreen ?? this.catGreen,
    catSky: catSky ?? this.catSky,
    catRose: catRose ?? this.catRose,
    catViolet: catViolet ?? this.catViolet,
    onCat: onCat ?? this.onCat,
    avatar: avatar ?? this.avatar,
    onAvatar: onAvatar ?? this.onAvatar,
    warnStrong: warnStrong ?? this.warnStrong,
    gold: gold ?? this.gold,
    borderStrong: borderStrong ?? this.borderStrong,
    brand: brand ?? this.brand,
  );

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      page: mix(page, other.page),
      card: mix(card, other.card),
      cardSoft: mix(cardSoft, other.cardSoft),
      line: mix(line, other.line),
      controlLine: mix(controlLine, other.controlLine),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      inkMuted: mix(inkMuted, other.inkMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentSoft: mix(accentSoft, other.accentSoft),
      onAccentSoft: mix(onAccentSoft, other.onAccentSoft),
      headerFrom: mix(headerFrom, other.headerFrom),
      headerTo: mix(headerTo, other.headerTo),
      onHeader: mix(onHeader, other.onHeader),
      onHeaderSoft: mix(onHeaderSoft, other.onHeaderSoft),
      headerLine: mix(headerLine, other.headerLine),
      ok: mix(ok, other.ok),
      okSoft: mix(okSoft, other.okSoft),
      warn: mix(warn, other.warn),
      warnSoft: mix(warnSoft, other.warnSoft),
      bad: mix(bad, other.bad),
      badSoft: mix(badSoft, other.badSoft),
      catGold: mix(catGold, other.catGold),
      catGreen: mix(catGreen, other.catGreen),
      catSky: mix(catSky, other.catSky),
      catRose: mix(catRose, other.catRose),
      catViolet: mix(catViolet, other.catViolet),
      onCat: mix(onCat, other.onCat),
      avatar: mix(avatar, other.avatar),
      onAvatar: mix(onAvatar, other.onAvatar),
      warnStrong: mix(warnStrong, other.warnStrong),
      gold: mix(gold, other.gold),
      borderStrong: mix(borderStrong, other.borderStrong),
      brand: mix(brand, other.brand),
    );
  }
}

extension AppPaletteContext on BuildContext {
  /// The palette of the current theme. Read it in `build`, so that a theme
  /// change is followed at once.
  AppPalette get colors {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ?? (theme.brightness == Brightness.dark ? AppPalette.night : AppPalette.day);
  }
}

/// WCAG contrast ratio between two opaque colors.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

/// Google's own colors for its sign-in button (its branding guidelines): the
/// light button by day, the dark one at night. Not the app's tokens: Google
/// asks for these.
abstract final class GoogleButtonColors {
  static const lightFill = Color(0xFFFFFFFF);
  static const lightLine = Color(0xFF747775);
  static const lightText = Color(0xFF1F1F1F);
  static const darkFill = Color(0xFF131314);
  static const darkLine = Color(0xFF8E918F);
  static const darkText = Color(0xFFE3E3E3);
}
