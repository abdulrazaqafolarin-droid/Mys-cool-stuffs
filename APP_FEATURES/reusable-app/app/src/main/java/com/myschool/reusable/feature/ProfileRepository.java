package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;

import org.json.JSONObject;

import java.util.LinkedHashMap;
import java.util.Map;

/** Profile view/update (AccountActivity + EditProfileActivity). */
public class ProfileRepository {

    private final Context context;

    public ProfileRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public ApiResponse loadProfile() {
        int userId = SessionManager.get().getUserId();
        return ApiClient.get(AppConfig.PROFILE + userId, null);
    }

    /** POST the same fields as EditProfileActivity.saveAction(). */
    public ApiResponse updateProfile(Map<String, Object> fields) {
        Map<String, Object> p = new LinkedHashMap<>(fields);
        p.put("user_id", SessionManager.get().getUserId());
        return ApiClient.post(AppConfig.EDIT_PROFILE, p);
    }

    /** Convenience builder for the common fields. */
    public ApiResponse updateBasicProfile(String firstName, String lastName, String displayName,
                                          String phone, String username, String email,
                                          String gender, String aboutMe, String interests,
                                          String hobbies, String base64Image) {
        Map<String, Object> p = new LinkedHashMap<>();
        p.put("first_name", firstName);
        p.put("last_name", lastName);
        p.put("display_name", displayName);
        p.put("phone", phone);
        p.put("username", username);
        p.put("email", email);
        p.put("gender", gender);
        p.put("about_me", aboutMe);
        p.put("interest", interests);
        p.put("hobbies", hobbies);
        if (base64Image != null && !base64Image.isEmpty()) p.put("image", base64Image);
        return updateProfile(p);
    }

    public JSONObject currentUserJson() {
        return SessionManager.get().getUser() == null
                ? new JSONObject()
                : SessionManager.get().getUser().toJson();
    }
}
