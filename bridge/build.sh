#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$ROOT_DIR/.." && pwd)"
OUT_DIR="$ROOT_DIR/build"

# shellcheck source=../scripts/common.sh
source "$REPO_DIR/scripts/common.sh"
detect_android_sdk

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/res_compiled" "$OUT_DIR/gen" "$OUT_DIR/classes" "$OUT_DIR/dex"

# 1. Compile resources with aapt2
"$BUILD_TOOLS/aapt2" compile --dir "$ROOT_DIR/res" -o "$OUT_DIR/res_compiled/res.zip"

# 2. Link resources and generate R.java + base APK
"$BUILD_TOOLS/aapt2" link \
  -o "$OUT_DIR/unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest "$ROOT_DIR/AndroidManifest.xml" \
  --java "$OUT_DIR/gen" \
  --min-sdk-version 33 \
  --target-sdk-version 33 \
  "$OUT_DIR/res_compiled/res.zip"

# 3. Compile Java sources
javac --release 11 \
  -cp "$ANDROID_JAR" \
  -d "$OUT_DIR/classes" \
  "$OUT_DIR/gen/io/github/bvans/miuiesimbridge/R.java" \
  "$ROOT_DIR"/src/io/github/bvans/miuiesimbridge/*.java

# 4. Convert class files to DEX
"$BUILD_TOOLS/d8" \
  --min-api 33 \
  --lib "$ANDROID_JAR" \
  --output "$OUT_DIR/dex" \
  "$OUT_DIR"/classes/io/github/bvans/miuiesimbridge/*.class

# 5. Add classes.dex into APK
(cd "$OUT_DIR/dex" && zip -q "$OUT_DIR/unsigned.apk" classes.dex)

# 6. Align APK
"$BUILD_TOOLS/zipalign" -f -p 4 "$OUT_DIR/unsigned.apk" "$OUT_DIR/aligned.apk"

# 7. Sign APK (v2 + v3)
resolve_signing_keystore "$REPO_DIR/build/signing"
"$BUILD_TOOLS/apksigner" sign \
  --v1-signing-enabled false \
  --v2-signing-enabled true \
  --v3-signing-enabled true \
  --ks "$KEYSTORE_PATH" \
  --ks-pass "pass:$KEYSTORE_PASSWORD" \
  --key-pass "pass:$KEY_PASSWORD" \
  --ks-key-alias "$KEY_ALIAS" \
  --out "$OUT_DIR/MiuiEsimBridge.apk" \
  "$OUT_DIR/aligned.apk"

"$BUILD_TOOLS/apksigner" verify --verbose "$OUT_DIR/MiuiEsimBridge.apk"
ls -lh "$OUT_DIR/MiuiEsimBridge.apk"
