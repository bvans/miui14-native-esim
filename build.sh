#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
STAGE_DIR="$REPO_DIR/build/module-stage"
DIST_DIR="$REPO_DIR/dist"
PREBUILT_LPA="$REPO_DIR/prebuilt/MIUIEsimLPA/MIUIEsimLPA.apk"

# shellcheck source=scripts/common.sh
source "$REPO_DIR/scripts/common.sh"
detect_android_sdk

# Verify official unmodified MIUIEsimLPA.apk integrity
echo "==> Verifying prebuilt MIUIEsimLPA.apk checksum"
(cd "$REPO_DIR/prebuilt/MIUIEsimLPA" && sha256sum -c MIUIEsimLPA.apk.sha256)

# Resolve one signing keystore shared by bridge and overlay APKs
resolve_signing_keystore "$REPO_DIR/build/signing"

echo "==> Building MiuiEsimBridge.apk"
bash "$REPO_DIR/bridge/build.sh"

echo "==> Building MiuiTeleServiceEsimZhOverlay.apk"
bash "$REPO_DIR/overlay/build.sh"

# Read module version from module.prop (allow CI override via MODULE_VERSION)
VERSION="${MODULE_VERSION:-$(awk -F= '/^version=/{print $2; exit}' "$REPO_DIR/module/module.prop")}"
OUT_ZIP="$DIST_DIR/miui14-native-esim-${VERSION}.zip"

echo "==> Staging KernelSU/Magisk module ($VERSION)"
rm -rf "$STAGE_DIR"
mkdir -p \
  "$STAGE_DIR/system/product/priv-app/MIUIEsimLPA" \
  "$STAGE_DIR/system/product/priv-app/MiuiEsimBridge" \
  "$STAGE_DIR/system/product/overlay" \
  "$DIST_DIR"

cp -a "$REPO_DIR/module/." "$STAGE_DIR/"
cp "$PREBUILT_LPA" "$STAGE_DIR/system/product/priv-app/MIUIEsimLPA/MIUIEsimLPA.apk"
cp "$REPO_DIR/bridge/build/MiuiEsimBridge.apk" "$STAGE_DIR/system/product/priv-app/MiuiEsimBridge/MiuiEsimBridge.apk"
cp "$REPO_DIR/overlay/build/MiuiTeleServiceEsimZhOverlay.apk" "$STAGE_DIR/system/product/overlay/MiuiTeleServiceEsimZhOverlay.apk"

# Ensure executable permissions on module scripts
chmod 0755 \
  "$STAGE_DIR/customize.sh" \
  "$STAGE_DIR/service.sh" \
  "$STAGE_DIR/link-route.sh" \
  "$STAGE_DIR/action.sh" \
  "$STAGE_DIR/uninstall.sh"

# Package module zip
rm -f "$OUT_ZIP" "${OUT_ZIP}.sha256"
(cd "$STAGE_DIR" && zip -r -9 -q "$OUT_ZIP" .)
(cd "$DIST_DIR" && sha256sum "$(basename "$OUT_ZIP")" > "$(basename "$OUT_ZIP").sha256")

echo "==> Packaged successfully:"
ls -lh "$OUT_ZIP"
cat "${OUT_ZIP}.sha256"
