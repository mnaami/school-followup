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
  const ThemeChrome({super.key, required this.child, this.writePage = setDocumentTheme});

  final Widget child;

  /// Writes the page color to the web page (`setDocumentTheme`); tests watch it.
  final void Function(Color page) writePage;

  @override
  State<ThemeChrome> createState() => _ThemeChromeState();
}

class _ThemeChromeState extends State<ThemeChrome> {
  Color? _page;

  /// The palette the theme is going to: `MaterialApp` animates between two
  /// themes, and `context.colors` is a blend on every frame of the change.
  /// Reading `context.colors` also makes this widget hear of a theme change.
  AppPalette _target(BuildContext context) {
    final shown = context.colors;
    return context.findAncestorWidgetOfExactType<AnimatedTheme>()?.data.extension<AppPalette>() ?? shown;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs on every frame of a theme change: write only a new target.
    final page = _target(context).page;
    if (page != _page) {
      _page = page;
      widget.writePage(page);
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: systemOverlayStyleOf(_target(context)),
    child: widget.child,
  );
}
