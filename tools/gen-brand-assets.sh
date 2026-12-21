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

# The window behind Flutter, between the splash and the first frame, is the page
# color of each theme (palette `page`: day #F8FAFC, night #0F172A), not the
# system's black or white. flutter_native_splash rewrites styles.xml and puts
# `?android:colorBackground` back in NormalTheme: point it at our color again.
# values-night follows the phone's night mode, like the splash itself: a user
# who chose night on a day phone (or the reverse) gets the other native splash
# and window color until Flutter's first frame, which has the chosen theme.
# Accepted. The web splash does follow the choice (web/index.html).
RES=android/app/src/main/res
write_page_color() { # dir, color
  mkdir -p "$RES/$1"
  cat >"$RES/$1/page_color.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="page_background">$2</color>
</resources>
XML
}
write_page_color values "#F8FAFC"
write_page_color values-night "#0F172A"
for styles in "$RES"/values/styles.xml "$RES"/values-night/styles.xml "$RES"/values-v31/styles.xml "$RES"/values-night-v31/styles.xml; do
  sed -i.bak 's#<item name="android:windowBackground">?android:colorBackground</item>#<item name="android:windowBackground">@color/page_background</item>#' "$styles"
  rm -f "$styles.bak"
done
