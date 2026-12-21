import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as gsi;

/// On the web Google requires its own button (Google Identity Services); the
/// signed-in account arrives on `GoogleSignIn.instance.authenticationEvents`.
Widget googleWebButton(String language) => gsi.renderButton(
      configuration: gsi.GSIButtonConfiguration(
        locale: language,
        size: gsi.GSIButtonSize.large,
        text: gsi.GSIButtonText.continueWith,
        minimumWidth: 300,
      ),
    );
