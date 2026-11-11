package com.tinydisplay;

import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.provider.Settings;

import androidx.preference.ListPreference;
import androidx.preference.Preference;
import androidx.preference.PreferenceFragmentCompat;
import androidx.preference.PreferenceManager;

import com.android.settingslib.collapsingtoolbar.CollapsingToolbarBaseActivity;

/**
 * Settings > Display > Rear screen. Built from the same SettingsLib pieces as
 * Settings' own sub-pages (collapsing toolbar, main switch bar, footer) with
 * Theme.SubSettingsBase, so it looks like part of Settings.
 */
public class TinyDisplaySettingsActivity extends CollapsingToolbarBaseActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (savedInstanceState == null) {
            getSupportFragmentManager().beginTransaction()
                    .replace(com.android.settingslib.collapsingtoolbar.R.id.content_frame,
                            new SettingsFragment())
                    .commit();
        }
    }

    public static class SettingsFragment extends PreferenceFragmentCompat
            implements SharedPreferences.OnSharedPreferenceChangeListener {

        private RearPreviewPreference mPreview;

        @Override
        public void onCreatePreferences(Bundle savedInstanceState, String rootKey) {
            setPreferencesFromResource(R.xml.tinydisplay_preferences, rootKey);
            mPreview = findPreference("rear_preview");
            updateBrightnessSummary();
            Preference notif = findPreference("notification_access");
            if (notif != null) {
                notif.setOnPreferenceClickListener(p -> {
                    try {
                        startActivity(new Intent(
                                Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS)
                                .putExtra(Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME,
                                        new android.content.ComponentName(requireContext(),
                                                NotificationListener.class).flattenToString()));
                    } catch (Exception e) {
                        startActivity(new Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS));
                    }
                    return true;
                });
            }
        }

        @Override
        public void onResume() {
            super.onResume();
            updateNotificationAccess();
            PreferenceManager.getDefaultSharedPreferences(requireContext())
                    .registerOnSharedPreferenceChangeListener(this);
            TinyDisplayService.setFrameListener(frame -> {
                if (mPreview != null) mPreview.update(frame);
            });
            if (PreferenceManager.getDefaultSharedPreferences(requireContext())
                    .getBoolean("sub_screen_enabled", false)) {
                // Keep the renderer alive so the preview has a live source.
                requireContext().startForegroundService(
                        new Intent(requireContext(), TinyDisplayService.class));
            }
        }

        @Override
        public void onPause() {
            super.onPause();
            TinyDisplayService.setFrameListener(null);
            PreferenceManager.getDefaultSharedPreferences(requireContext())
                    .unregisterOnSharedPreferenceChangeListener(this);
        }

        /** Only shown while access is missing; the feature needs it. */
        private void updateNotificationAccess() {
            Preference notif = findPreference("notification_access");
            if (notif == null) return;
            String flat = Settings.Secure.getString(requireContext().getContentResolver(),
                    "enabled_notification_listeners");
            boolean granted = flat != null && flat.contains(requireContext().getPackageName());
            notif.setVisible(!granted);
        }

        @Override
        public void onSharedPreferenceChanged(SharedPreferences sp, String key) {
            if ("brightness".equals(key)) {
                updateBrightnessSummary();
            }
            if ("sub_screen_enabled".equals(key) || "background_service_enabled".equals(key)) {
                BootPanelState.mirror(requireContext());
                // The service applies (or stops itself for) the new state.
                requireContext().startForegroundService(
                        new Intent(requireContext(), TinyDisplayService.class));
            }
            requireContext().sendBroadcast(new Intent("com.tinydisplay.CONFIG_CHANGED"));
        }

        private void updateBrightnessSummary() {
            ListPreference bp = findPreference("brightness");
            if (bp != null && bp.getEntry() != null) {
                bp.setSummary(bp.getEntry());
            }
        }
    }
}
