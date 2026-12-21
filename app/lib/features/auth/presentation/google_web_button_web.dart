import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as gsi;
import 'package:web/web.dart' as web;

import '../../../core/config.dart';

/// On the web Google requires its own button (Google Identity Services); the
/// signed-in account arrives on `GoogleSignIn.instance.authenticationEvents`.
/// [dark]: Google's black button, for the night look; else its outlined one.
Widget googleWebButton(String language, {bool dark = false}) => gsi.renderButton(
      configuration: gsi.GSIButtonConfiguration(
        locale: language,
        theme: dark ? gsi.GSIButtonTheme.filledBlack : gsi.GSIButtonTheme.outline,
        shape: gsi.GSIButtonShape.pill,
        size: gsi.GSIButtonSize.large,
        text: gsi.GSIButtonText.continueWith,
        minimumWidth: 300,
      ),
    );

/// Google's script fixes the language of its button when it loads (see
/// `web/index.html`), so after a language change the page is loaded again.
void reloadGoogleLanguage() {
  if (googleClientId.isNotEmpty) web.window.location.reload();
}
