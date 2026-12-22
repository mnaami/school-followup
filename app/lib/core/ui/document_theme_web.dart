import 'package:flutter/painting.dart';
import 'package:web/web.dart' as web;

import 'document_theme.dart' show cssColor;

/// Sets the browser's `theme-color` and the page's background to [page], the
/// ground of the current theme: the address bar and the overscroll follow it.
void setDocumentTheme(Color page) {
  final css = cssColor(page);
  web.document
      .querySelector('meta[name="theme-color"]')
      ?.setAttribute('content', css);
  (web.document.documentElement as web.HTMLElement?)?.style.backgroundColor = css;
  web.document.body?.style.backgroundColor = css;
}
