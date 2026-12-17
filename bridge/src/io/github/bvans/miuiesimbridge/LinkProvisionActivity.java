package io.github.bvans.miuiesimbridge;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;
import android.widget.Toast;

/**
 * Transparent handoff activity for Android/Apple eSIM universal links and LPA URIs.
 */
public class LinkProvisionActivity extends Activity {
    private static final String TAG = "MiuiEsimBridge";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        handleIntent(getIntent());
        finish();
    }

    private void handleIntent(Intent intent) {
        if (intent == null) {
            return;
        }
        Uri data = intent.getData();
        String activationCode = ActivationCodeParser.extractFromUri(data);
        if (activationCode != null) {
            Log.i(TAG, "Forwarding eSIM link activation to MIUI native LPA");
            MiuiLpaLauncher.launchDownload(this, activationCode);
            return;
        }
        // If link has no valid carddata, fall back to native QR scanner/manual entry when host matches.
        if (data != null && ("esimsetup.android.com".equalsIgnoreCase(data.getHost())
                || "esimsetup.apple.com".equalsIgnoreCase(data.getHost()))) {
            Log.w(TAG, "No valid carddata in provisioning link; opening MIUI QR scanner");
            MiuiLpaLauncher.launchScanner(this);
            return;
        }
        Toast.makeText(this, R.string.toast_invalid_code, Toast.LENGTH_SHORT).show();
    }
}
