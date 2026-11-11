package com.tinydisplay;

import android.content.Context;
import android.content.SharedPreferences;
import android.preference.PreferenceManager;
import android.util.Log;

import com.tinydisplay.hal.TinyLcdHal;

/**
 * Rear screen state before the first unlock.
 *
 * The CO5300 driver powers the panel at boot (black frame) and keeps it on
 * until TinyDisplay applies its settings, which needs the credential-encrypted
 * preferences and so waits for BOOT_COMPLETED, i.e. the first unlock. A phone
 * left at the SIM PIN / lock screen kept the panel powered for hours.
 *
 * The master on/off state is mirrored into device-protected storage whenever
 * it is known (after unlock), so at LOCKED_BOOT_COMPLETED the receiver can
 * power the panel down right away when the rear screen is disabled. With no
 * mirror yet (first boot after this update) nothing changes until unlock.
 */
final class BootPanelState {
    private static final String TAG = "TinyDisplayBoot";
    private static final String PREFS = "boot_panel_state";
    private static final String KEY_OFF = "panel_off";

    private BootPanelState() {}

    /** Rear screen disabled in the (credential-encrypted) settings. */
    static boolean isDisabled(SharedPreferences prefs) {
        return !prefs.getBoolean("background_service_enabled", true)
                || !prefs.getBoolean("sub_screen_enabled", false);
    }

    /** Call with the user's settings available (after unlock). */
    static void mirror(Context context) {
        SharedPreferences prefs = PreferenceManager.getDefaultSharedPreferences(context);
        boolean off = isDisabled(prefs);
        SharedPreferences dp = deviceProtected(context);
        if (!dp.contains(KEY_OFF) || dp.getBoolean(KEY_OFF, false) != off) {
            dp.edit().putBoolean(KEY_OFF, off).apply();
            Log.i(TAG, "Boot panel state: " + (off ? "off" : "on"));
        }
    }

    static boolean offAtBoot(Context context) {
        return deviceProtected(context).getBoolean(KEY_OFF, false);
    }

    /** Hard-off as TinyDisplayService does with the master switch off. */
    static void powerOff() {
        TinyLcdHal hal = new TinyLcdHal();
        if (!hal.connect()) return;
        hal.setBacklight(0);
        hal.setBlEnable(0);
        hal.setPower(0);
        hal.disconnect();
        Log.i(TAG, "Rear screen disabled: panel powered off before unlock");
    }

    private static SharedPreferences deviceProtected(Context context) {
        return context.createDeviceProtectedStorageContext()
                .getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }
}
