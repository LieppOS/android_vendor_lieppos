package com.tinydisplay;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import android.preference.PreferenceManager;
import android.util.Log;

public class BootReceiver extends BroadcastReceiver {

    private static final String TAG = "TinyDisplayBoot";

    @Override
    public void onReceive(Context context, Intent intent) {
        if (Intent.ACTION_LOCKED_BOOT_COMPLETED.equals(intent.getAction())) {
            // Before the first unlock: only the mirrored on/off state is readable.
            if (BootPanelState.offAtBoot(context)) {
                final PendingResult pending = goAsync();
                new Thread(() -> {
                    try {
                        BootPanelState.powerOff();
                    } finally {
                        pending.finish();
                    }
                }, "TinyDisplayBootOff").start();
            }
            return;
        }
        if (Intent.ACTION_BOOT_COMPLETED.equals(intent.getAction())) {
            BootPanelState.mirror(context);
            SharedPreferences prefs = PreferenceManager.getDefaultSharedPreferences(context);
            if (BootPanelState.isDisabled(prefs)) {
                Log.i(TAG, "Boot completed — rear screen disabled");
                final PendingResult pending = goAsync();
                new Thread(() -> {
                    try {
                        BootPanelState.powerOff();
                    } finally {
                        pending.finish();
                    }
                }, "TinyDisplayBootOff").start();
                return;
            }

            Log.i(TAG, "Boot completed — starting TinyDisplayService");
            Intent svc = new Intent(context, TinyDisplayService.class);
            svc.putExtra(TinyDisplayService.EXTRA_BOOT_COMPLETED, true);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(svc);
            } else {
                context.startService(svc);
            }
        }
    }
}
