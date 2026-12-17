#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$ROOT_DIR/.." && pwd)"
OUT_DIR="$ROOT_DIR/build"

# shellcheck source=../scripts/common.sh
source "$REPO_DIR/scripts/common.sh"
detect_android_sdk

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

# 1. Compile and link static RRO resources
"$BUILD_TOOLS/aapt2" compile --dir "$ROOT_DIR/res" -o "$OUT_DIR/res.zip"
"$BUILD_TOOLS/aapt2" link \
  -o "$OUT_DIR/unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest "$ROOT_DIR/AndroidManifest.xml" \
  --min-sdk-version 33 \
  --target-sdk-version 33 \
  "$OUT_DIR/res.zip"

# 2. Align APK
"$BUILD_TOOLS/zipalign" -f -p 4 "$OUT_DIR/unsigned.apk" "$OUT_DIR/aligned.apk"

# 3. Sign APK (v2 + v3)
resolve_signing_keystore "$REPO_DIR/build/signing"
"$BUILD_TOOLS/apksigner" sign \
  --v1-signing-enabled false \
  --v2-signing-enabled true \
  --v3-signing-enabled true \
  --ks "$KEYSTORE_PATH" \
  --ks-pass "pass:$KEYSTORE_PASSWORD" \
  --key-pass "pass:$KEY_PASSWORD" \
  --ks-key-alias "$KEY_ALIAS" \
  --out "$OUT_DIR/MiuiTeleServiceEsimZhOverlay.apk" \
  "$OUT_DIR/aligned.apk"

"$BUILD_TOOLS/apksigner" verify --verbose "$OUT_DIR/MiuiTeleServiceEsimZhOverlay.apk"
ls -lh "$OUT_DIR/MiuiTeleServiceEsimZhOverlay.apk"
