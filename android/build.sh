#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Locate the Android SDK. On Debian/Ubuntu, the Debian android-sdk packages work.
SDK="${ANDROID_SDK:-${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/lib/android-sdk}}}"
ANDROID_JAR="${ANDROID_JAR:-$SDK/platforms/android-23/android.jar}"
if [ ! -f "$ANDROID_JAR" ]; then
  echo "Android platform jar not found: $ANDROID_JAR" >&2
  echo "Set ANDROID_SDK / ANDROID_JAR to a platform (API 23+) android.jar." >&2
  exit 1
fi

if [ -n "${BUILD_TOOLS:-}" ]; then
  :
elif [ -d "$SDK/build-tools/debian" ]; then
  BUILD_TOOLS="$SDK/build-tools/debian"
else
  BUILD_TOOLS="$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -n 1 || true)"
fi
if [ -z "${BUILD_TOOLS:-}" ] || [ ! -x "$BUILD_TOOLS/aapt2" ]; then
  echo "Android build-tools not found. Set BUILD_TOOLS to a directory containing aapt2, zipalign and apksigner." >&2
  exit 1
fi

JAVA="${JAVA:-java}"
JAVAC="${JAVAC:-javac}"
AAPT2="$BUILD_TOOLS/aapt2"
ZIPALIGN="$BUILD_TOOLS/zipalign"
APKSIGNER="$BUILD_TOOLS/apksigner"
R8="${R8_JAR:-$PWD/tools/r8.jar}"

if [ ! -f "$R8" ]; then
  mkdir -p "$(dirname "$R8")"
  echo "Downloading R8 9.6.3 (D8 dexer)..."
  curl -fL --retry 2 -o "$R8" "https://dl.google.com/dl/android/maven2/com/android/tools/r8/9.6.3/r8-9.6.3.jar"
fi

rm -rf build/classes build/dex build/gen build/res.zip build/base.apk build/unsigned.apk
mkdir -p build/classes build/dex build/gen
"$AAPT2" compile --dir res -o build/res.zip
"$AAPT2" link -o build/base.apk -I "$ANDROID_JAR" --manifest AndroidManifest.xml -R build/res.zip --java build/gen --auto-add-overlay
"$JAVAC" -source 8 -target 8 -bootclasspath "$ANDROID_JAR" -d build/classes $(find src -name "*.java")
"$JAVA" -cp "$R8" com.android.tools.r8.D8 --min-api 23 --lib "$ANDROID_JAR" --output build/dex $(find build/classes -name "*.class")
python3 - <<'PY'
import zipfile
with zipfile.ZipFile("build/base.apk", "a", zipfile.ZIP_DEFLATED) as z:
    z.write("assets/counter6.html", "assets/counter6.html")
    z.write("build/dex/classes.dex", "classes.dex")
PY
"$ZIPALIGN" -f -p 4 build/base.apk build/unsigned.apk

if [ -n "${KEYSTORE:-}" ]; then
  : "${KEYSTORE_PASS:?Set KEYSTORE_PASS to sign the APK}"
  KEY_ALIAS="${KEY_ALIAS:-counter6}"
  KEY_PASS="${KEY_PASS:-$KEYSTORE_PASS}"
  "$APKSIGNER" sign --ks "$KEYSTORE" --ks-key-alias "$KEY_ALIAS" --ks-pass "pass:$KEYSTORE_PASS" --key-pass "pass:$KEY_PASS" --v1-signing-enabled true --v2-signing-enabled true --out build/counter6.apk build/unsigned.apk
  echo "Signed APK: $(pwd)/build/counter6.apk"
else
  cp build/unsigned.apk build/counter6-unsigned.apk
  echo "Unsigned APK: $(pwd)/build/counter6-unsigned.apk"
fi
