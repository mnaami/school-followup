import 'package:flutter/painting.dart';

export 'document_theme_io.dart'
    if (dart.library.js_interop) 'document_theme_web.dart';

/// `#RRGGBB` of [color], for CSS.
String cssColor(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
