#!/system/bin/sh
# KernelSU module installer for MIUI 14 Native eSIM (cupid + removable eUICC)
SKIPUNZIP=0

SDK=$(getprop ro.build.version.sdk)
if [ "$SDK" != "33" ]; then
    abort "! Unsupported Android SDK: $SDK (requires Android 13 / SDK 33)"
fi

HW_ESIM=$(getprop ro.vendor.miui.support_esim)
case "$HW_ESIM" in
    ''|0|false) ;;
    *)
        abort "! Hardware eSIM property ro.vendor.miui.support_esim=$HW_ESIM is active; refusing to install removable-eUICC module"
        ;;
esac

ui_print "- Installing MIUI 14 Native eSIM + Provisioning Bridge"

# Remove any user-space test installation of the bridge so the priv-app copy takes effect cleanly.
if pm path --user 0 io.github.bvans.miuiesimbridge 2>/dev/null | grep -q '/data/app/'; then
    ui_print "- Removing user-installed MiuiEsimBridge before priv-app mount"
    pm uninstall io.github.bvans.miuiesimbridge >/dev/null 2>&1 || true
fi

# Disable known conflicting eUICC modules so EuiccService stays uniquely bound to com.miui.euicc.
for conflict in miui14_esim_enhanced miui_native_lpa_lab; do
    if [ -d "/data/adb/modules/$conflict" ] && [ ! -f "/data/adb/modules/$conflict/disable" ]; then
        ui_print "- Disabling conflicting module: $conflict"
        touch "/data/adb/modules/$conflict/disable"
    fi
done

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/link-route.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "- Done. Reboot to activate native MIUI eSIM + bridge."
