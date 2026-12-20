import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config.dart';

/// `GoogleSignIn.initialize` may be called only once per app run.
Future<void>? _initialization;

Future<void> ensureGoogleInitialized() => _initialization ??= GoogleSignIn.instance.initialize(
      // The web signs in with the web client id; Android asks for an ID token
      // whose audience is that same web client id (the server client id).
      clientId: kIsWeb ? googleClientId : null,
      serverClientId: kIsWeb ? null : googleClientId,
    );

/// Forgets the Google account chosen on this device (Android and the web),
/// so the next user of a shared tablet is not offered it. Does nothing where
/// Google sign-in is not configured. May throw: callers treat it as best effort.
final googleSignOutProvider = Provider<Future<void> Function()>((ref) => () async {
      if (googleClientId.isEmpty) return;
      if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) return;
      await ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    });
