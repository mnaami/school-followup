import '../../l10n/app_localizations.dart';

/// A 0..1 fraction as `nn.n٪`: one decimal, Western digits, the Arabic percent
/// sign (from the ARB). NaN, negative and infinite inputs are clamped into 0..1.
String formatPercent(double fraction, AppLocalizations l) {
  final f = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 1.0);
  // `+ 0.0` turns -0.0 into 0.0.
  return l.percentValue((f * 100 + 0.0).toStringAsFixed(1));
}
