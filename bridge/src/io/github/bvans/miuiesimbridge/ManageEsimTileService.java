package io.github.bvans.miuiesimbridge;

import android.content.ComponentName;
import android.content.Intent;
import android.service.quicksettings.Tile;
import android.service.quicksettings.TileService;
import android.telephony.euicc.EuiccManager;
import android.util.Log;
import android.widget.Toast;

/**
 * Quick Settings tile providing one-tap access to MIUI native eSIM management,
 * even on single-SIM (SIM1 absent) setups where MIUI TeleService hides the SIM2 entry.
 */
public class ManageEsimTileService extends TileService {
    private static final String TAG = "MiuiEsimBridge";
    private static final String ACTION_MANAGE_EUICC =
            "android.telephony.euicc.action.MANAGE_EMBEDDED_SUBSCRIPTIONS";

    @Override
    public void onStartListening() {
        super.onStartListening();
        Tile tile = getQsTile();
        if (tile != null) {
            tile.setLabel(getString(R.string.qs_tile_esim_label));
            tile.setState(MiuiLpaLauncher.isNativeLpaEnabled(this)
                    ? Tile.STATE_INACTIVE
                    : Tile.STATE_UNAVAILABLE);
            tile.updateTile();
        }
    }

    @Override
    public void onClick() {
        super.onClick();
        unlockAndRun(this::openNativeEsimManager);
    }

    @SuppressWarnings("deprecation")
    private void openNativeEsimManager() {
        if (!MiuiLpaLauncher.isNativeLpaEnabled(this)) {
            Toast.makeText(this, R.string.toast_esim_not_ready, Toast.LENGTH_LONG).show();
            return;
        }
        EuiccManager euiccManager = getSystemService(EuiccManager.class);
        Intent intent;
        if (euiccManager != null && euiccManager.isEnabled()) {
            Log.i(TAG, "QS tile -> MANAGE_EMBEDDED_SUBSCRIPTIONS");
            intent = new Intent(ACTION_MANAGE_EUICC);
        } else {
            // Fallback to Dual SIM & mobile networks where our static RRO provides
            // a direct platform-signed entry into com.miui.euicc/.ui.main.MainActivity.
            Log.w(TAG, "EuiccManager not enabled (e.g. post hot-swap); opening MobileNetworkSettings");
            intent = new Intent();
            intent.setComponent(new ComponentName(
                    "com.android.phone",
                    "com.android.phone.settings.MobileNetworkSettings"));
        }
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        try {
            startActivityAndCollapse(intent);
        } catch (Exception e) {
            Log.e(TAG, "Failed to open native eSIM manager from QS tile", e);
            Toast.makeText(this, R.string.toast_launch_failed, Toast.LENGTH_LONG).show();
        }
    }
}
