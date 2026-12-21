import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/features/auth/presentation/google_button.dart';

void main() {
  testWidgets("the GIS package's English loading text is never visible, its space is kept", (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            // What google_sign_in_web shows until its SDK is ready.
            child: GoogleWebButtonFrame(child: Text('Getting ready')),
          ),
        ),
      ),
    );
    final text = tester.renderObject<RenderParagraph>(find.text('Getting ready'));
    expect(text.text.style?.color?.a, 0, reason: 'a neutral, blank placeholder');
    expect(tester.getSize(find.byType(GoogleWebButtonFrame)).height, AppSize.minTouch);
  });

  test('web/index.html loads Google Identity Services in the app language, Arabic by default', () {
    // GIS words its button from the script URL's `hl`, whatever the button's
    // `locale`; google_identity_services_web injects the script without one.
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains("'https://accounts.google.com/gsi/client'"));
    expect(html, contains("var language = 'ar';"));
    expect(html, contains("localStorage.getItem('flutter.app_language')"), reason: 'where shared_preferences keeps it');
    expect(
      html.indexOf('gsi/client'),
      lessThan(html.indexOf('flutter_bootstrap.js')),
      reason: 'hooked before the app can inject the script',
    );
    // Restored before the rewrite, which may throw (Trusted Types enforced).
    final hook = html.substring(html.indexOf('instanceof HTMLScriptElement'));
    expect(hook.indexOf('Node.prototype.appendChild = append'), lessThan(hook.indexOf("child.src = gsi + '?hl='")));
    expect(hook, contains('try {'));
    expect(hook, contains('catch (e)'));
  });
}
