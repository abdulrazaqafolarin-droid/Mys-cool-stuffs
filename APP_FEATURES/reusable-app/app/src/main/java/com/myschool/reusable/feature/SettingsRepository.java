package com.myschool.reusable.feature;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.net.Uri;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.model.CustomSettings;

import org.json.JSONObject;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** App version / update check, sync date and white-label settings. */
public class SettingsRepository {

    private final Context context;

    public SettingsRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public static class UpdateInfo {
        public String version = "";
        public String downloadUrl = "";
        public boolean updateAvailable;
        public String currentVersion = "";
    }

    public String currentVersion() {
        try {
            PackageInfo info = context.getPackageManager()
                    .getPackageInfo(context.getPackageName(), 0);
            return info.versionName == null ? "" : info.versionName;
        } catch (PackageManager.NameNotFoundException e) {
            return "";
        }
    }

    /** Reproduces AppSettingsService.alertNewAppUpdate(). */
    public UpdateInfo checkForUpdate() {
        UpdateInfo info = new UpdateInfo();
        info.currentVersion = currentVersion();
        ApiResponse r = ApiClient.get(AppConfig.APP_INFO, null);
        if (!r.ok) return info;
        JSONObject data = r.dataObject();
        if (data == null) return info;
        info.version = data.optString("version", "");
        info.downloadUrl = data.optString("download_url", "");
        info.updateAvailable = isNewer(info.version, info.currentVersion);
        return info;
    }

    /** Numeric x.y.z comparison; any missing part is treated as zero. */
    public static boolean isNewer(String remote, String current) {
        int[] a = parse(remote);
        int[] b = parse(current);
        for (int i = 0; i < 3; i++) {
            if (a[i] > b[i]) return true;
            if (a[i] < b[i]) return false;
        }
        return false;
    }

    private static int[] parse(String version) {
        int[] out = new int[3];
        if (version == null) return out;
        String[] parts = version.trim().split("\\.");
        for (int i = 0; i < out.length && i < parts.length; i++) {
            try { out[i] = Integer.parseInt(parts[i].replaceAll("[^0-9].*$", "")); }
            catch (Exception ignored) {}
        }
        return out;
    }

    public void openStore(Activity activity) {
        String pkg = activity.getPackageName();
        try {
            activity.startActivity(new Intent(Intent.ACTION_VIEW,
                    Uri.parse("market://details?id=" + pkg)));
        } catch (ActivityNotFoundException e) {
            activity.startActivity(new Intent(Intent.ACTION_VIEW,
                    Uri.parse("https://play.google.com/store/apps/details?id=" + pkg)));
        }
    }

    public long lastSync() {
        return prefs().getLong(AppConfig.PREF_LAST_SYNC, 0L);
    }

    public void saveLastSync(long seconds) {
        prefs().edit().putLong(AppConfig.PREF_LAST_SYNC, seconds).apply();
    }

    public String lastSyncDate() {
        long value = lastSync();
        if (value <= 0) return "Never";
        return new SimpleDateFormat("MMMM d, yyyy", Locale.US).format(new Date(value * 1000L));
    }

    public CustomSettings customSettings() {
        return SessionManager.get().getCustomSettings();
    }

    public void saveCustomSettings(CustomSettings settings) {
        SessionManager.get().setCustomSettings(settings);
    }

    public String appName() {
        return customSettings().app_name;
    }

    private SharedPreferences prefs() {
        return context.getSharedPreferences(AppConfig.PREF_SYNC, Context.MODE_PRIVATE);
    }
}
