#!/usr/bin/env bash
# Compile le module et produit dist/cmbypass.apk.
# Usage: ./build.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

APP_NAME="cmbypass"
MANIFEST="AndroidManifest.xml"
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/home/deck/Android/Sdk}}"

# --- JDK -------------------------------------------------------------------
if [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/javac" ]; then
  :
elif command -v javac >/dev/null 2>&1; then
  JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v javac)")")")"
else
  echo "!! javac introuvable : installe un JDK 17+ ou définis JAVA_HOME" >&2
  exit 1
fi
export JAVA_HOME
export PATH="$JAVA_HOME/bin:$PATH"

# --- SDK Android -----------------------------------------------------------
if [ -n "${ANDROID_BUILD_TOOLS:-}" ]; then
  BUILD_TOOLS="$ANDROID_BUILD_TOOLS"
else
  BUILD_TOOLS="$(ls -d "$SDK"/build-tools/*/ 2>/dev/null | sort -V | tail -1 || true)"
  BUILD_TOOLS="${BUILD_TOOLS%/}"
fi
if [ -z "$BUILD_TOOLS" ] || [ ! -x "$BUILD_TOOLS/aapt2" ]; then
  echo "!! build-tools Android introuvables dans $SDK/build-tools" >&2
  exit 1
fi

if [ -n "${ANDROID_JAR:-}" ]; then
  :
else
  for candidate in "$SDK"/platforms/android-*/android.jar; do
    [ -f "$candidate" ] && ANDROID_JAR="$candidate"
  done
fi
if [ -z "${ANDROID_JAR:-}" ] || [ ! -f "$ANDROID_JAR" ]; then
  echo "!! android.jar introuvable dans $SDK/platforms" >&2
  exit 1
fi

# --- Signature -------------------------------------------------------------
KEYSTORE="${KEYSTORE_PATH:-out/debug.keystore}"
KEYSTORE_PASS="${KEYSTORE_PASS:-android}"
KEY_ALIAS="${KEY_ALIAS:-androiddebugkey}"
KEY_PASS="${KEY_PASS:-$KEYSTORE_PASS}"

mkdir -p out dist
if [ ! -f "$KEYSTORE" ]; then
  echo "==> Génération du keystore de debug"
  keytool -genkeypair -keystore "$KEYSTORE" -storepass "$KEYSTORE_PASS" \
    -alias "$KEY_ALIAS" -keypass "$KEY_PASS" -keyalg RSA -keysize 2048 \
    -validity 10000 -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi

# --- Compilation -----------------------------------------------------------
echo "==> Compilation Java"
rm -rf out/classes out/dex
mkdir -p out/classes out/dex
# Les stubs Xposed servent uniquement à la compilation : seul com.cmbypass est
# empaqueté dans le DEX, le bridge Vector fournit les vraies classes au runtime.
javac --release 8 -Xlint:-options -d out/classes $(find stubs src -name '*.java')

echo "==> DEX (com.cmbypass uniquement)"
"$BUILD_TOOLS/d8" --release --min-api 26 --lib "$ANDROID_JAR" \
  --output out/dex out/classes/com/cmbypass/*.class

echo "==> Manifest + assets"
"$BUILD_TOOLS/aapt2" link -o out/base-unaligned.apk \
  --manifest "$MANIFEST" -I "$ANDROID_JAR" -A assets \
  --min-sdk-version 26 --target-sdk-version 36

cp out/base-unaligned.apk out/withdex.apk
(cd out && zip -q -j withdex.apk dex/classes.dex)

echo "==> Alignement + signature"
"$BUILD_TOOLS/zipalign" -f 4 out/withdex.apk out/aligned.apk
"$BUILD_TOOLS/apksigner" sign \
  --ks "$KEYSTORE" --ks-pass "pass:$KEYSTORE_PASS" \
  --key-pass "pass:$KEY_PASS" --out "dist/$APP_NAME.apk" out/aligned.apk

echo "==> OK: dist/$APP_NAME.apk ($(du -h "dist/$APP_NAME.apk" | cut -f1))"
