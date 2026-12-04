package com.myschool.reusable.model;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/** White-label branding/contact block returned as data.custom_settings. */
public class CustomSettings {
    public String app_name = "MySchool";
    public String company_name = "MySchool";
    public String app_logo = "";
    public String website = "http://myschool.ng";
    public List<String> emails = new ArrayList<>();
    public List<String> phones = new ArrayList<>();

    public static CustomSettings fromJson(JSONObject o) {
        CustomSettings s = new CustomSettings();
        if (o == null) return s;
        s.app_name = o.optString("app_name", s.app_name);
        s.company_name = o.optString("company_name", s.company_name);
        s.app_logo = o.optString("app_logo", "");
        s.website = o.optString("website", s.website);
        JSONArray e = o.optJSONArray("emails");
        if (e != null) for (int i = 0; i < e.length(); i++) s.emails.add(e.optString(i));
        JSONArray p = o.optJSONArray("phones");
        if (p != null) for (int i = 0; i < p.length(); i++) s.phones.add(p.optString(i));
        return s;
    }

    public JSONObject toJson() {
        JSONObject o = new JSONObject();
        try {
            o.put("app_name", app_name);
            o.put("company_name", company_name);
            o.put("app_logo", app_logo);
            o.put("website", website);
            o.put("emails", new JSONArray(emails));
            o.put("phones", new JSONArray(phones));
        } catch (Exception ignored) {}
        return o;
    }
}
