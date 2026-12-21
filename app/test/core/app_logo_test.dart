import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/app_logo.dart';
import 'package:school_followup/l10n/app_localizations.dart';

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('ar'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

String _asset(WidgetTester t) {
  final loader = t.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader;
  return (loader as SvgAssetLoader).assetName;
}

void main() {
  testWidgets('largeLogoUsesFullMark', (t) async {
    await t.pumpWidget(_host(const AppLogo(size: 48)));
    expect(_asset(t), 'assets/brand/mark.svg');
  });

  testWidgets('smallLogoReducesToOneBar', (t) async {
    await t.pumpWidget(_host(const AppLogo(size: 24)));
    expect(_asset(t), 'assets/brand/mark_small_light.svg');
    await t.pumpWidget(
      _host(const AppLogo(size: 24, variant: AppLogoVariant.onTeal)),
    );
    expect(_asset(t), 'assets/brand/mark_small.svg');
  });

  testWidgets('logoIsNeverMirrored', (t) async {
    await t.pumpWidget(_host(const AppLogo()));
    final dir = Directionality.of(t.element(find.byType(SvgPicture)));
    expect(dir, TextDirection.ltr);
  });

  testWidgets('lockupShowsNameAndTagline', (t) async {
    await t.pumpWidget(_host(const BrandLockup()));
    expect(find.text('متابعة الحفظ'), findsOneWidget);
    expect(find.text('لحلقات تحفيظ القرآن'), findsOneWidget);
  });

  testWidgets('logoHasSemanticsLabel', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_host(const AppLogo()));
    expect(find.bySemanticsLabel('متابعة الحفظ'), findsOneWidget);
    handle.dispose();
  });
}
