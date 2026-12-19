/// A 0..1 fraction as `nn.n٪`: one decimal, Western digits, Arabic percent sign.
/// NaN, negative and infinite inputs are clamped into 0..1.
String formatPercent(double fraction) {
  final f = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 1.0);
  // `+ 0.0` turns -0.0 into 0.0.
  return '${(f * 100 + 0.0).toStringAsFixed(1)}٪';
}
