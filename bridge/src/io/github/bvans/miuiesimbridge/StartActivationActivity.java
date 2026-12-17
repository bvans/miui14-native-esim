package io.github.bvans.miuiesimbridge;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.telephony.euicc.DownloadableSubscription;
import android.util.Log;

/**
 * Handles android.service.euicc.action.START_EUICC_ACTIVATION dispatched by TeleService
 * (EuiccPublicActionUiDispatcherActivity), which MIUIEsimLPA v1.5.7 omits from its manifest.
 */
public class StartActivationActivity extends Activity {
    private static final String TAG = "MiuiEsimBridge";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        boolean ok = dispatchActivation(getIntent());
        setResult(ok ? RESULT_OK : RESULT_CANCELED);
        finish();
    }

    private boolean dispatchActivation(Intent intent) {
        String activationCode = extractActivationCode(intent);
        if (activationCode != null) {
            Log.i(TAG, "START_EUICC_ACTIVATION with activation code -> MIUI ActiveStatusActivity");
            return MiuiLpaLauncher.launchDownload(this, activationCode);
        }
        Log.i(TAG, "START_EUICC_ACTIVATION without code -> MIUI CaptureActivity");
        return MiuiLpaLauncher.launchScanner(this);
    }

    private String extractActivationCode(Intent intent) {
        if (intent == null) {
            return null;
        }
        if (intent.getData() != null) {
            String fromUri = ActivationCodeParser.extractFromUri(intent.getData());
            if (fromUri != null) {
                return fromUri;
            }
        }
        DownloadableSubscription subObj = intent.getParcelableExtra(
                "android.telephony.euicc.extra.EMBEDDED_SUBSCRIPTION_DOWNLOADABLE_SUBSCRIPTION",
                DownloadableSubscription.class);
        if (subObj != null) {
            String fromSub = ActivationCodeParser.normalize(subObj.getEncodedActivationCode());
            if (fromSub != null) {
                return fromSub;
            }
        }
        String[] extraKeys = {
            "carddata",
            "activationCode",
            "android.telephony.euicc.extra.ACTIVATION_CODE",
            "com.miui.euicc.extra.ACTIVATE_CODE"
        };
        for (String key : extraKeys) {
            String normalized = ActivationCodeParser.normalize(intent.getStringExtra(key));
            if (normalized != null) {
                return normalized;
            }
        }
        return null;
    }
}
