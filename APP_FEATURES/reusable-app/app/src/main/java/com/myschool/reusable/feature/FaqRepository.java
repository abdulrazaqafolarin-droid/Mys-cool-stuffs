package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** FAQ / Q&A: categories, questions, ask/edit/delete, my questions, notification flag. */
public class FaqRepository {

    private final Context context;

    public FaqRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public List<JSONObject> categories() {
        return array(ApiClient.get(AppConfig.FAQ_CATEGORIES, null));
    }

    public List<JSONObject> categoryItems(int categoryId) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("category_id", String.valueOf(categoryId));
        return array(ApiClient.get(AppConfig.FAQ_CATEGORY_ITEMS, p));
    }

    public JSONObject question(int questionId) {
        ApiResponse r = ApiClient.get(AppConfig.FAQ_QUESTION + questionId, null);
        return r.ok ? r.dataObject() : null;
    }

    public List<JSONObject> userQuestions() {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        return array(ApiClient.get(AppConfig.FAQ_USER_QUESTIONS, p));
    }

    public ApiResponse ask(int categoryId, String question) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("category_id", String.valueOf(categoryId));
        p.put("question", question);
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        return ApiClient.get(AppConfig.FAQ_STORE, p);
    }

    public ApiResponse edit(int questionId, String question) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("question_id", String.valueOf(questionId));
        p.put("question", question);
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        return ApiClient.get(AppConfig.FAQ_EDIT, p);
    }

    public ApiResponse delete(int questionId) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("question_id", String.valueOf(questionId));
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        return ApiClient.get(AppConfig.FAQ_DELETE, p);
    }

    public ApiResponse setNotification(int questionId, boolean enabled) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("question_id", String.valueOf(questionId));
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        p.put("send_notification", enabled ? "1" : "0");
        return ApiClient.get(AppConfig.FAQ_NOTIFICATION, p);
    }

    private List<JSONObject> array(ApiResponse r) {
        List<JSONObject> out = new ArrayList<>();
        if (!r.ok) return out;
        JSONArray arr = r.dataArray();
        if (arr == null) {
            JSONObject data = r.dataObject();
            if (data != null) {
                arr = data.optJSONArray("items");
                if (arr == null) arr = data.optJSONArray("questions");
                if (arr == null) arr = data.optJSONArray("categories");
            }
        }
        if (arr == null) return out;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o != null) out.add(o);
        }
        return out;
    }
}
