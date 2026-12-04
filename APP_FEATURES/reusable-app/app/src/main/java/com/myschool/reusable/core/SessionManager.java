package com.myschool.reusable.core;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;

import com.myschool.reusable.model.CustomSettings;
import com.myschool.reusable.model.User;

import org.json.JSONObject;

/**
 * Replaces CurrentUserService + UserFunctions.logout.
 * Persists the signed-in user and white-label settings in SharedPreferences.
 */
public final class SessionManager {

    private static SessionManager instance;

    private final Context context;
    private User user;
    private CustomSettings customSettings;

    private SessionManager(Context context) {
        this.context = context.getApplicationContext();
        load();
    }

    public static synchronized SessionManager init(Context context) {
        if (instance == null) instance = new SessionManager(context);
        return instance;
    }

    public static SessionManager get() {
        if (instance == null) throw new IllegalStateException("Call SessionManager.init(context) first");
        return instance;
    }

    private SharedPreferences prefs() {
        return context.getSharedPreferences(AppConfig.PREF_SESSION, Context.MODE_PRIVATE);
    }

    private void load() {
        try {
            String json = prefs().getString(AppConfig.PREF_USER, null);
            if (json != null) user = User.fromJson(new JSONObject(json));
            String settings = prefs().getString(AppConfig.PREF_CUSTOM_SETTINGS, null);
            if (settings != null) customSettings = CustomSettings.fromJson(new JSONObject(settings));
        } catch (Exception ignored) {}
        if (customSettings == null) customSettings = new CustomSettings();
    }

    public boolean isLoggedIn() {
        return user != null && user.id > 0;
    }

    public User getUser() {
        return user;
    }

    public int getUserId() {
        return user == null ? 0 : user.id;
    }

    public String getFirstName() {
        return user == null ? "" : user.first_name;
    }

    public String getUserName() {
        return user == null ? "" : user.username;
    }

    public boolean isAccountActivated() {
        return user != null && user.account_status == 1;
    }

    public void setUser(User user) {
        this.user = user;
        prefs().edit().putString(AppConfig.PREF_USER, user == null ? null : user.toJson().toString()).apply();
    }

    public void activateAccount() {
        if (user != null) {
            user.account_status = 1;
            setUser(user);
        }
    }

    public CustomSettings getCustomSettings() {
        if (customSettings == null) customSettings = new CustomSettings();
        return customSettings;
    }

    public void setCustomSettings(CustomSettings settings) {
        this.customSettings = settings;
        prefs().edit().putString(AppConfig.PREF_CUSTOM_SETTINGS,
                settings == null ? null : settings.toJson().toString()).apply();
    }

    /** Sends the user to the login screen when not signed in; returns true when signed in. */
    public boolean checkLogin(Activity activity, Class<?> loginActivity) {
        if (!isLoggedIn()) {
            Intent intent = new Intent(activity, loginActivity);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);
            activity.startActivity(intent);
            activity.finish();
            return false;
        }
        return true;
    }

    /** Reproduces CurrentUserService.logout(): clears user and cached sync/order/settings. */
    public void logout() {
        user = null;
        customSettings = new CustomSettings();
        prefs().edit().clear().apply();
        context.getSharedPreferences(AppConfig.PREF_SYNC, Context.MODE_PRIVATE).edit().clear().apply();
        context.getSharedPreferences(AppConfig.PREF_ORDER, Context.MODE_PRIVATE).edit().clear().apply();
        context.getSharedPreferences(AppConfig.PREF_APP, Context.MODE_PRIVATE).edit().clear().apply();
    }
}
