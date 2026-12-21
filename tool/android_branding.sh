#!/usr/bin/env bash
# Puts the app's own mark into the Android project: launcher icon, adaptive icon
# and splash. Runs after `flutter create`, so the default Flutter logo never
# reaches a release build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RES="$ROOT/android/app/src/main/res"
ICON="$ROOT/assets/icon/icon.png"
SPLASH="$ROOT/assets/icon/splash.png"
MARK="$ROOT/assets/icon/mark.png"

if [ ! -d "$RES" ]; then
  echo "no android/app/src/main/res — run flutter create first" >&2
  exit 1
fi

if [ ! -f "$ICON" ] || [ ! -f "$SPLASH" ] || [ ! -f "$MARK" ]; then
  echo "assets/icon/icon.png or splash.png is missing: keeping what is there"
  exit 0
fi

if ! command -v convert >/dev/null 2>&1; then
  echo "imagemagick is not here: the dart packages already did the work"
  exit 0
fi

# 1. the launcher icon, every density the store wants
for entry in "mdpi 48" "hdpi 72" "xhdpi 96" "xxhdpi 144" "xxxhdpi 192"; do
  set -- $entry
  mkdir -p "$RES/mipmap-$1"
  convert "$ICON" -resize "${2}x${2}" "$RES/mipmap-$1/ic_launcher.png"
  echo "icon  mipmap-$1 ${2}px"
done

# 2. the adaptive icon: a green field with the mark in the middle
mkdir -p "$RES/mipmap-anydpi-v26"
for entry in "mdpi 108" "hdpi 162" "xhdpi 216" "xxhdpi 324" "xxxhdpi 432"; do
  set -- $entry
  mkdir -p "$RES/mipmap-$1"
  convert -size "${2}x${2}" xc:none \
    \( "$MARK" -resize "$(( $2 * 58 / 100 ))x$(( $2 * 58 / 100 ))" \) \
    -gravity center -composite "$RES/mipmap-$1/ic_launcher_foreground.png"
  convert -size "${2}x${2}" xc:"#FFFFFF" "$RES/mipmap-$1/ic_launcher_background.png"
done

cat > "$RES/mipmap-anydpi-v26/ic_launcher.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
XML

# 3. the splash: white, with the mark in the middle
for entry in "mdpi 240" "hdpi 360" "xhdpi 480" "xxhdpi 720" "xxxhdpi 960"; do
  set -- $entry
  mkdir -p "$RES/drawable-$1"
  convert -size "${2}x${2}" xc:none \
    \( "$MARK" -resize "$(( $2 * 46 / 100 ))x$(( $2 * 46 / 100 ))" \) \
    -gravity center -composite "$RES/drawable-$1/splash.png"
  echo "splash drawable-$1 ${2}px"
done

mkdir -p "$RES/drawable"
cp "$RES/drawable-xxxhdpi/splash.png" "$RES/drawable/splash.png"

cat > "$RES/drawable/launch_background.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@android:color/white" />
    <item>
        <bitmap android:gravity="center" android:src="@drawable/splash" />
    </item>
</layer-list>
XML

cat > "$RES/drawable-v21/launch_background.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@android:color/white" />
    <item>
        <bitmap android:gravity="center" android:src="@drawable/splash" />
    </item>
</layer-list>
XML

# 4. Android 12 wants the icon, not a bitmap, on its splash
mkdir -p "$RES/values-v31"
cat > "$RES/values-v31/styles.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowSplashScreenBackground">#FFFFFF</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/splash</item>
        <item name="android:windowSplashScreenAnimationDuration">200</item>
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
</resources>
XML

# 4b. the permissions notifications need
MANIFEST="$ROOT/android/app/src/main/AndroidManifest.xml"
if [ -f "$MANIFEST" ]; then
  if ! grep -q "POST_NOTIFICATIONS" "$MANIFEST"; then
    sed -i 's|<application|<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>\n    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n    <application|' "$MANIFEST"
  fi
  echo "permissions: $(grep -c 'uses-permission' "$MANIFEST") declared"
fi

# 5. the name under the icon
MANIFEST="$ROOT/android/app/src/main/AndroidManifest.xml"
if [ -f "$MANIFEST" ]; then
  sed -i 's/android:label="[^"]*"/android:label="Solorise"/' "$MANIFEST"
  echo "label: $(grep -o 'android:label="[^"]*"' "$MANIFEST" | head -1)"
fi

echo "branding done: icon, adaptive icon, splash, Android 12 splash, name"
