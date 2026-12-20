import 'package:web/web.dart' as web;

/// Removes the inline `#splash` of `web/index.html` once Flutter has drawn.
void removeWebSplash() {
  web.document.getElementById('splash')?.remove();
}
