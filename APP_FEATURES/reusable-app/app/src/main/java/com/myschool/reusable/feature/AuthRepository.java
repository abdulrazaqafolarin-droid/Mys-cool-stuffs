package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.DeviceId;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.model.CustomSettings;
import com.myschool.reusable.model.User;

import org.json.JSONObject;

import java.util.LinkedHashMap;
import java.util.Map;

/** Login, registration, logout and activation-code validation. */
public class AuthRepository {

    private final Context context;

    public AuthRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public ApiResponse login(String username, String password) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("username", username);
        p.put("password", password);
        p.put("device_id", DeviceId.get(context));
        p.put("source", AppConfig.SOURCE);

        ApiResponse r = ApiClient.get(AppConfig.LOGIN, p);
        if (r.ok) {
            JSONObject data = r.dataObject();
            JSONObject userJson = data == null ? null : data.optJSONObject(AppConfig.KEY_USER);
            if (userJson != null) {
                User user = User.fromLoginJson(userJson);
                // Reproduce UserLoginTask: clear the previous user's caches first.
                SessionManager.get().logout();
                SessionManager.get().setUser(user);
                JSONObject settings = data.optJSONObject(AppConfig.KEY_CUSTOM_SETTINGS);
                if (settings != null) {
                    SessionManager.get().setCustomSettings(CustomSettings.fromJson(settings));
                }
            } else {
                return ApiResponse.failure("Could not parse user data.");
            }
        }
        return r;
    }

    public ApiResponse register(User user, String password) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("first_name", user.first_name);
        p.put("last_name", user.last_name);
        p.put("email", user.email);
        p.put("phone", user.phone);
        p.put("username", user.username);
        p.put("password", password);
        p.put("source", AppConfig.SOURCE);

        ApiResponse r = ApiClient.get(AppConfig.REGISTER, p);
        if (r.ok) {
            JSONObject data = r.dataObject();
            if (data != null) {
                user.id = data.optInt(AppConfig.KEY_USER_ID, user.id);
                user.created_on = data.optString("created_on", user.created_on);
                user.account_status = 0;
                SessionManager.get().setUser(user);
            }
        }
        return r;
    }

    /** Validates an activation code and marks the current local user as activated. */
    public ApiResponse validateActivationCode(String code, String deviceId) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("activation_code", code);
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        p.put("device_id", deviceId == null ? DeviceId.get(context) : deviceId);
        p.put("source", AppConfig.SOURCE);

        ApiResponse r = ApiClient.get(AppConfig.VALIDATE_CODE, p);
        if (r.ok) {
            SessionManager.get().activateAccount();
            JSONObject data = r.dataObject();
            if (data != null) {
                JSONObject settings = data.optJSONObject(AppConfig.KEY_CUSTOM_SETTINGS);
                if (settings != null) {
                    SessionManager.get().setCustomSettings(CustomSettings.fromJson(settings));
                }
            }
        }
        return r;
    }

    public void logout() {
        SessionManager.get().logout();
    }

    /** The app opens the website's password-reset page in a web viewer. */
    public String forgotPasswordUrl() {
        return AppConfig.BASE_URL + "password/reset";
    }

    public String deviceId() {
        return DeviceId.get(context);
    }
}
