import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_followup/app.dart';
import 'package:school_followup/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/retry_policy.dart';

void main() {
  testWidgets('app renders right-to-left with the Arabic title and UI font', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            appBar: AppBar(title: Text(AppLocalizations.of(context).appTitle)),
            body: Builder(
              builder: (context) => Column(
                children: [
                  Text('dir:${Directionality.of(context).name}', key: const Key('dir')),
                  Text(
                    'font:${DefaultTextStyle.of(context).style.fontFamily}',
                    key: const Key('font'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        retry: appRetry,
        overrides: [
          routerProvider.overrideWithValue(router),
          sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        ],
        child: const SchoolFollowupApp(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byKey(const Key('dir')));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(AppLocalizations.of(context).appTitle, 'متابعة الحفظ');
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('متابعة الحفظ')), findsOneWidget);
    expect(DefaultTextStyle.of(context).style.fontFamily, 'IBMPlexSansArabic');
    expect(Localizations.localeOf(context), const Locale('ar'));
  });
}
