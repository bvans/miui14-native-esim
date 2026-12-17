#!/system/bin/sh
# Wait for boot completion and configure MIUI native eSIM runtime state safely.
export PATH=/system/bin:/system/xbin
MODDIR=${0%/*}

# Never run on devices where hardware eSIM GPIO switching is active.
case "$(getprop ro.vendor.miui.support_esim)" in
    ''|0|false) ;;
    *) exit 0 ;;
esac

# Wait for Android boot and PackageManager readiness (bounded wait).
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 120 ]; do
    sleep 1
    i=$((i + 1))
done

i=0
while ! pm path --user 0 com.miui.euicc >/dev/null 2>&1 && [ "$i" -lt 60 ]; do
    sleep 1
    i=$((i + 1))
done

# 1. Enable MIUI LPA software gate (safe when ro.vendor.miui.support_esim is false).
settings --user 0 put secure is_enable_esim_for_user 1

# 2. Ensure com.miui.euicc has runtime permissions and device-identifier AppOps required by SGP.22 ES9+.
pm grant --user 0 com.miui.euicc android.permission.READ_PHONE_STATE >/dev/null 2>&1 || true
pm grant --user 0 com.miui.euicc android.permission.CAMERA >/dev/null 2>&1 || true
pm grant --user 0 com.miui.euicc android.permission.POST_NOTIFICATIONS >/dev/null 2>&1 || true
appops set --user 0 com.miui.euicc READ_PHONE_STATE allow >/dev/null 2>&1 || true
appops set --user 0 com.miui.euicc READ_DEVICE_IDENTIFIERS allow >/dev/null 2>&1 || true

# 3. Ensure direct App Links routing for esimsetup.android.com / esimsetup.apple.com.
if [ -x "$MODDIR/link-route.sh" ]; then
    sh "$MODDIR/link-route.sh" apply >/dev/null 2>&1 || true
fi
