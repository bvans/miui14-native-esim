#!/system/bin/sh
export PATH=/system/bin:/system/xbin
MODDIR=${0%/*}
OUT=/sdcard/Download/miui14_native_esim_diag.txt

# Pipe through cat so Binder commands (cmd/pm/settings) never receive a /sdcard FUSE fd.
{
    echo "=== Device ==="
    echo "device=$(getprop ro.product.device) sdk=$(getprop ro.build.version.sdk) rom=$(getprop ro.build.version.incremental)"
    echo "ro.vendor.miui.support_esim=$(getprop ro.vendor.miui.support_esim)"
    echo "gsm.sim.state=$(getprop gsm.sim.state)"
    echo "is_enable_esim_for_user=$(settings --user 0 get secure is_enable_esim_for_user </dev/null 2>&1)"
    echo "=== Feature & Packages ==="
    pm list features </dev/null 2>&1 | grep -i euicc || true
    pm path --user 0 com.miui.euicc </dev/null 2>&1 || true
    pm path --user 0 io.github.bvans.miuiesimbridge </dev/null 2>&1 || true
    echo "=== MIUIEsimLPA AppOps ==="
    appops get com.miui.euicc </dev/null 2>&1 | grep -iE 'READ_PHONE_STATE|READ_DEVICE_IDENTIFIERS' || true
    echo "=== PhoneStatusProvider (slot 1) ==="
    content call --uri content://com.android.phone.settings --method shouldShowEsimManagerForGoogleLPA --extra phone_id:i:1 </dev/null 2>&1 || true
    echo "=== EuiccController ==="
    dumpsys econtroller </dev/null 2>&1 | grep -E 'curState=|mSelectedComponent=|mActiveCommandCount=' || true
    echo "=== Link Routing ==="
    sh "$MODDIR/link-route.sh" status </dev/null 2>&1
} | cat > "$OUT"

cat "$OUT"
echo
echo "Saved diagnostics to: $OUT"
