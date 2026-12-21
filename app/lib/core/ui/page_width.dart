import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// The main content of a home or list page, centered and at most
/// [AppSize.pageMaxWidth] wide, so a wide web window does not stretch it.
/// A no-op on a phone. Wraps the page body; the app bar stays full width.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSize.pageMaxWidth),
      child: child,
    ),
  );
}
