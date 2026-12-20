#!/usr/bin/env bash
# Regenerates every brand raster and the native icon/splash files from the SVGs
# in app/assets/brand. The outputs are committed, so a fresh checkout builds
# without running this.
set -euo pipefail
cd "$(dirname "$0")/../app"
if ! command -v rsvg-convert >/dev/null 2>&1; then
  echo "rsvg-convert is missing. Install it first: brew install librsvg" >&2
  exit 1
fi
B=assets/brand
render() { rsvg-convert -w "$2" -h "$2" "$B/$1.svg" -o "$B/png/$3.png"; }
mkdir -p "$B/png"
render icon_full 1024 icon_full
render icon_foreground 1024 icon_foreground
render icon_monochrome 1024 icon_monochrome
render splash_android12 288 splash_android12_288
render mark_on_teal 512 mark_on_teal_512
flutter pub run flutter_launcher_icons -f flutter_launcher_icons.yaml
flutter pub run flutter_native_splash:create --path=flutter_native_splash.yaml
