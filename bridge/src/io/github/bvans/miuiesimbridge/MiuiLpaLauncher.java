package io.github.bvans.miuiesimbridge;

import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.provider.Settings;
import android.util.Log;
import android.widget.Toast;

/**
 * Hands off eSIM provisioning requests directly to MIUI native LPA activities.
 */
final class MiuiLpaLauncher {
    private static final String TAG = "MiuiEsimBridge";
    private static final String MIUI_LPA_PKG = "com.miui.euicc";
    private static final String ACTIVE_STATUS_ACTIVITY = "com.miui.euicc.ui.active.ActiveStatusActivity";
    private static final String CAPTURE_ACTIVITY = "com.miui.euicc.ui.active.CaptureActivity";
    private static final String ACTION_ADD_ESIM = "com.miui.euicc.action.ADD_ESIM";
    private static final String EXTRA_ACTIVATE_TYPE = "com.miui.euicc.extra.ACTIVATE_TYPE";
    private static final String EXTRA_ACTIVATE_CHANNEL = "com.miui.euicc.extra.ACTIVATE_CHANNEL";
    private static final String EXTRA_ACTIVATE_CODE = "com.miui.euicc.extra.ACTIVATE_CODE";
    private static final String EXTRA_OPERATE_TYPE = "com.miui.euicc.extra.OPERATE_TYPE";

    private MiuiLpaLauncher() {
    }

    static boolean isNativeLpaEnabled(Context context) {
        return Settings.Secure.getInt(context.getContentResolver(), "is_enable_esim_for_user", 0) == 1;
    }

    static boolean launchDownload(Context context, String activationCode) {
        if (!isNativeLpaEnabled(context)) {
            Log.w(TAG, "Native MIUI eSIM switch is_enable_esim_for_user != 1");
            Toast.makeText(context, R.string.toast_esim_not_ready, Toast.LENGTH_LONG).show();
            return false;
        }
        Intent intent = new Intent(ACTION_ADD_ESIM);
        intent.setComponent(new ComponentName(MIUI_LPA_PKG, ACTIVE_STATUS_ACTIVITY));
        intent.putExtra(EXTRA_ACTIVATE_TYPE, "activate_manual");
        // MIUI ActiveStatusActivity skips Xiaomi Scanner referrer check when channel is "lpa".
        intent.putExtra(EXTRA_ACTIVATE_CHANNEL, "lpa");
        intent.putExtra(EXTRA_ACTIVATE_CODE, activationCode);
        intent.putExtra(EXTRA_OPERATE_TYPE, "scan");
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_CLEAR_TASK);
        try {
            context.startActivity(intent);
            return true;
        } catch (Exception e) {
            Log.e(TAG, "Failed to launch MIUI ActiveStatusActivity", e);
            Toast.makeText(context, R.string.toast_launch_failed, Toast.LENGTH_LONG).show();
            return false;
        }
    }

    static boolean launchScanner(Context context) {
        if (!isNativeLpaEnabled(context)) {
            Log.w(TAG, "Native MIUI eSIM switch is_enable_esim_for_user != 1");
            Toast.makeText(context, R.string.toast_esim_not_ready, Toast.LENGTH_LONG).show();
            return false;
        }
        Intent intent = new Intent();
        intent.setComponent(new ComponentName(MIUI_LPA_PKG, CAPTURE_ACTIVITY));
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        try {
            context.startActivity(intent);
            return true;
        } catch (Exception e) {
            Log.e(TAG, "Failed to launch MIUI CaptureActivity", e);
            Toast.makeText(context, R.string.toast_launch_failed, Toast.LENGTH_LONG).show();
            return false;
        }
    }
}
