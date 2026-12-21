import 'package:web/web.dart' as web;

/// Sets `<html lang>`, for screen readers and the browser's translation offer.
void setDocumentLanguage(String code) {
  web.document.documentElement?.setAttribute('lang', code);
}
