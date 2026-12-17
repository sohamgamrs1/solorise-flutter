#!/usr/bin/env bash
# Copies the home screen widget into the generated Android project and registers
# it, so `flutter create` can never leave the app without it.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/android-widget"
PKG_DIR="$ROOT/android/app/src/main/java/com/solorise/solorise"
RES="$ROOT/android/app/src/main/res"
MANIFEST="$ROOT/android/app/src/main/AndroidManifest.xml"

if [ ! -d "$RES" ]; then
  echo "no android project yet"
  exit 0
fi

mkdir -p "$PKG_DIR" "$RES/layout" "$RES/xml" "$RES/drawable"
cp "$SRC/src/SoloriseWidget.kt" "$PKG_DIR/"
cp "$SRC/res/layout/widget_solorise.xml" "$RES/layout/"
cp "$SRC/res/xml/widget_info.xml" "$RES/xml/"
cp "$SRC/res/drawable/widget_background.xml" "$RES/drawable/"
cp "$SRC/res/values-widget.xml" "$RES/values/widget_strings.xml"
echo "widget copied"

python3 - "$MANIFEST" <<'PY'
import sys, pathlib

path = pathlib.Path(sys.argv[1])
text = path.read_text()
if "SoloriseWidget" in text:
    print("receiver already registered")
    sys.exit(0)

receiver = '''
        <receiver
            android:name=".SoloriseWidget"
            android:exported="false">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data
                android:name="android.appwidget.provider"
                android:resource="@xml/widget_info" />
        </receiver>
    </application>'''

text = text.replace("    </application>", receiver, 1)
path.write_text(text)
print("receiver registered")
PY
