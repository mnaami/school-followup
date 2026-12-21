import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The app-bar back of a detail page outside the tab bar. It pops when there
/// is a page below (respecting a page's own pop guard), else goes home, so a
/// page reached by a deep link or a cold start is never a dead end.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) => BackButton(
    onPressed: () async {
      final handled = await Navigator.of(context).maybePop();
      if (!handled && context.mounted) context.go('/');
    },
  );
}

/// Pops the page when there is one below, else goes home.
void popOrGoHome(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
  } else {
    context.go('/');
  }
}
