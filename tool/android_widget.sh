#!/usr/bin/env bash
# Copies the home screen widgets into the Android project and registers them.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/android-widget"
PKG_DIR="$ROOT/android/app/src/main/kotlin/com/solorise/solorise"
RES="$ROOT/android/app/src/main/res"
MANIFEST="$ROOT/android/app/src/main/AndroidManifest.xml"

if [ ! -d "$RES" ]; then
  echo "no android project yet: run flutter create first" >&2
  exit 1
fi

mkdir -p "$PKG_DIR" "$RES/layout" "$RES/xml" "$RES/drawable" "$RES/values"

# the three streak cards: light, dark, crimson
for name in SoloriseWidget DarkWidget CrimsonWidget; do
  cp "$SRC/src/$name.kt" "$PKG_DIR/"
done

# layouts are named widget_solorise, widget_dark, widget_crimson
cp "$SRC/res/layout/widget_solorise.xml" "$RES/layout/"
cp "$SRC/res/layout/widget_dark.xml" "$RES/layout/"
cp "$SRC/res/layout/widget_crimson.xml" "$RES/layout/"

# and their providers: widget_info, widget_dark_info, widget_crimson_info
cp "$SRC/res/xml/widget_info.xml" "$RES/xml/"
cp "$SRC/res/xml/widget_dark_info.xml" "$RES/xml/"
cp "$SRC/res/xml/widget_crimson_info.xml" "$RES/xml/"

cp "$SRC/res/drawable/widget_background.xml" "$RES/drawable/"
cp "$SRC/res/drawable/widget_dark_background.xml" "$RES/drawable/"
cp "$SRC/res/drawable/widget_crimson_background.xml" "$RES/drawable/"

# the widget strings the provider XML points at
cp "$SRC/res/values/widget_strings.xml" "$RES/values/"

python3 - "$MANIFEST" <<'PY'
import pathlib, sys

path = pathlib.Path(sys.argv[1])
if not path.exists():
    print("no manifest yet")
    sys.exit(0)

text = path.read_text()
cards = [
    ("SoloriseWidget", "widget_info"),
    ("DarkWidget", "widget_dark_info"),
    ("CrimsonWidget", "widget_crimson_info"),
]

added = 0
for klass, info in cards:
    if klass in text:
        continue
    block = f'''
        <receiver
            android:name=".{klass}"
            android:exported="false">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data
                android:name="android.appwidget.provider"
                android:resource="@xml/{info}" />
        </receiver>
'''
    text = text.replace("    </application>", block + "    </application>", 1)
    added += 1

path.write_text(text)
print(f"widgets registered: {added}")
PY

echo "widgets in place"
