/// A 0..1 fraction as `nn.n٪`: one decimal, Western digits, Arabic percent sign.
String formatPercent(double fraction) =>
    '${(fraction * 100).toStringAsFixed(1)}٪';
