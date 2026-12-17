#!/system/bin/sh
export PATH=/system/bin:/system/xbin
MODDIR=${0%/*}

# Restore software switch only on non-hardware-eSIM devices.
case "$(getprop ro.vendor.miui.support_esim)" in
    ''|0|false)
        settings --user 0 put secure is_enable_esim_for_user 0 >/dev/null 2>&1 || true
        ;;
esac

if [ -f "$MODDIR/link-route.sh" ]; then
    sh "$MODDIR/link-route.sh" restore >/dev/null 2>&1 || true
fi
