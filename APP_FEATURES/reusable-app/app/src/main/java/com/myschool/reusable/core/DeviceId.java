package com.myschool.reusable.core;

import android.content.Context;
import android.content.SharedPreferences;
import android.provider.Settings;
import android.telephony.TelephonyManager;
import android.text.TextUtils;

import java.security.MessageDigest;
import java.util.Random;

/**
 * Stable per-install device identifier. Mirrors DeviceID from the APK:
 * Android ID -> TelephonyManager device id -> random, then SHA-1.
 */
public final class DeviceId {

    private DeviceId() {}

    public static synchronized String get(Context context) {
        SharedPreferences prefs = context.getSharedPreferences(
                AppConfig.PREF_DEVICE, Context.MODE_PRIVATE);
        String id = prefs.getString(AppConfig.PREF_DEVICE_ID, null);
        if (TextUtils.isEmpty(id)) {
            id = generate(context);
            if (id != null) prefs.edit().putString(AppConfig.PREF_DEVICE_ID, id).commit();
        }
        return id;
    }

    @SuppressWarnings("deprecation")
    private static String generate(Context context) {
        String deviceId = null;
        try {
            deviceId = Settings.Secure.getString(context.getContentResolver(), Settings.Secure.ANDROID_ID);
        } catch (Exception ignored) {}

        if (TextUtils.isEmpty(deviceId) || "9774d56d682e549c".equals(deviceId)) {
            try {
                TelephonyManager tm = (TelephonyManager) context.getSystemService(Context.TELEPHONY_SERVICE);
                if (tm != null) deviceId = tm.getDeviceId();
            } catch (Exception ignored) {}
        }
        if (TextUtils.isEmpty(deviceId)) {
            deviceId = "myschool-" + new Random().nextLong();
        }
        return sha1(deviceId);
    }

    public static String sha1(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-1");
            byte[] digest = md.digest(input.getBytes("UTF-8"));
            StringBuilder sb = new StringBuilder();
            for (byte b : digest) sb.append(String.format("%02x", b & 0xff));
            return sb.toString();
        } catch (Exception e) {
            return String.valueOf(input.hashCode());
        }
    }
}
