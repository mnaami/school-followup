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
}
