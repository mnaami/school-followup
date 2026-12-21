import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'document_theme.dart';
import 'palette.dart';

/// What lies outside the widgets and follows the theme: the Android status and
/// navigation bars, the web page's `theme-color` and background. Wrap the whole
/// app in it, below the `Theme`; it rebuilds with every theme change.
///
/// A page with an app bar gets the same style from `AppBarTheme`; a page
/// without one (the login, a full-screen page) from the region here.
class ThemeChrome extends StatefulWidget {
  const ThemeChrome({super.key, required this.child});

  final Widget child;

  @override
  State<ThemeChrome> createState() => _ThemeChromeState();
}

class _ThemeChromeState extends State<ThemeChrome> {
  Color? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = context.colors.page;
    if (page != _page) {
      _page = page;
      setDocumentTheme(page);
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: systemOverlayStyleOf(context.colors),
    child: widget.child,
  );
}
