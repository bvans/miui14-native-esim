#!/system/bin/sh
# Manage Android 13 App Links routing for esimsetup.android.com -> MiuiEsimBridge -> MIUIEsimLPA.
# Idempotent and reversible with baseline backup under /data/adb/miui14-native-esim.
export PATH=/system/bin:/system/xbin
set -u
umask 077

PKG=io.github.bvans.miuiesimbridge
GMS=com.google.android.gms
GMS_CLASS=com.google.android.gms.esim.esimsetup.EsimSetupProvisioningActivity
GMS_COMP="$GMS/$GMS_CLASS"
HOSTS="esimsetup.android.com esimsetup.apple.com"
TEST_URL='https://esimsetup.android.com/esim_qrcode_provisioning?carddata=LPA%3A1%24example.invalid%24TEST'
STATE=/data/adb/miui14-native-esim

die() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" = "0" ] || die "Root required"

gms_component_state() {
    (
        dumpsys package "$GMS" 2>&1
        rc=$?
        echo "__DUMP_EXIT__ $rc"
    ) | awk -v full="$GMS_CLASS" -v short=".esim.esimsetup.EsimSetupProvisioningActivity" '
      /^__DUMP_EXIT__ / {done=1; rc=$2; next}
      /^[[:space:]]*User [0-9]+:/ {user=($0 ~ /^[[:space:]]*User 0:/); section=""; next}
      user && /^[[:space:]]*enabledComponents:/ {section="enabled"; next}
      user && /^[[:space:]]*disabledComponents:/ {section="disabled"; next}
      user && /:/ {section=""}
      user && ($1==full || $1==short) {if(section=="enabled" || section=="disabled") state=section}
      END {
        if (!done || rc!=0) exit 1
        print (state=="" ? "default" : state)
      }'
}

resolve_https() {
    cmd package resolve-activity --brief --user 0 \
        -a android.intent.action.VIEW \
        -c android.intent.category.DEFAULT \
        -c android.intent.category.BROWSABLE \
        -d "$TEST_URL" 2>&1
}

apply_route() {
    pm path --user 0 "$PKG" >/dev/null 2>&1 || die "Bridge package $PKG is not installed"

    mkdir -p "$STATE" || die "Cannot create state dir"
    chmod 700 "$STATE" || true

    if [ ! -f "$STATE/gms_baseline" ]; then
        before=$(gms_component_state) || before=default
        printf '%s\n' "$before" > "$STATE/gms_baseline"
    fi

    # Disable GMS eSIM provisioning activity so it does not compete for esimsetup.android.com.
    pm disable --user 0 "$GMS_COMP" >/dev/null 2>&1 || true

    # Mark MiuiEsimBridge as APPROVED (STATE=1 / VERIFIED[4]) for eSIM universal links.
    pm set-app-links --package "$PKG" 1 $HOSTS >/dev/null 2>&1 || true
    pm set-app-links-allowed --user 0 --package "$PKG" true >/dev/null 2>&1 || true
    pm set-app-links-user-selection --user 0 --package "$PKG" true $HOSTS >/dev/null 2>&1 || true

    echo "=== Applied Route ==="
    resolve_https
}

restore_route() {
    if pm path --user 0 "$PKG" >/dev/null 2>&1; then
        pm reset-app-links "$PKG" >/dev/null 2>&1 || true
        pm reset-app-links --user 0 "$PKG" >/dev/null 2>&1 || true
    fi
    if [ -f "$STATE/gms_baseline" ]; then
        orig=$(cat "$STATE/gms_baseline" 2>/dev/null || echo default)
        case "$orig" in
            default) pm default-state --user 0 "$GMS_COMP" >/dev/null 2>&1 || true ;;
            enabled) pm enable --user 0 "$GMS_COMP" >/dev/null 2>&1 || true ;;
            disabled) ;;
        esac
        rm -f "$STATE/gms_baseline"
    fi
    echo "Route restored."
}

status_route() {
    echo "=== Bridge package ==="
    pm path --user 0 "$PKG" 2>&1 || true
    echo "=== GMS EsimSetupProvisioningActivity state ==="
    gms_component_state 2>&1 || echo unknown
    echo "=== Domain owners (esimsetup.android.com) ==="
    pm get-app-link-owners --user 0 esimsetup.android.com 2>&1 || true
    echo "=== Resolve https://esimsetup.android.com/... ==="
    resolve_https
    echo "=== Resolve START_EUICC_ACTIVATION ==="
    cmd package resolve-activity --brief --user 0 -a android.service.euicc.action.START_EUICC_ACTIVATION -c android.service.euicc.category.EUICC_UI 2>&1 || true
}

case "${1:-status}" in
    status) status_route ;;
    apply) apply_route ;;
    restore) restore_route ;;
    *) die "Usage: $0 status|apply|restore" ;;
esac
