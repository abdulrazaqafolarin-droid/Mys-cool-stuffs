package com.myschool.reusable.model;

import org.json.JSONObject;

/** User row, matching the recovered UserModel table and login payload. */
public class User {
    public int id;
    public String first_name = "";
    public String last_name = "";
    public String display_name = "";
    public String username = "";
    public String email = "";
    public String phone = "";
    public String gender = "";
    public int comm_id;
    public String schooling_status = "";
    public String department = "";
    public String created_on = "";
    public int account_status;

    public boolean isActivated() {
        return account_status == 1;
    }

    public String fullName() {
        String name = (first_name + " " + last_name).trim();
        return name.isEmpty() ? display_name : name;
    }

    public static User fromLoginJson(JSONObject u) {
        User user = new User();
        if (u == null) return user;
        user.id = u.optInt("id");
        user.first_name = u.optString("first_name", "");
        user.last_name = u.optString("last_name", "");
        user.display_name = u.optString("display_name", "");
        user.username = u.optString("username", "");
        user.email = u.optString("email", "");
        user.phone = u.optString("phone", "");
        user.gender = u.optString("gender", "");
        user.comm_id = u.optInt("comm_id");
        user.schooling_status = u.optString("schooling_status", "");
        user.department = u.optString("department", u.optString("dept", ""));
        user.created_on = u.optString("created_on", "");
        Object activated = u.opt("is_activated");
        if (activated instanceof Boolean) {
            user.account_status = ((Boolean) activated) ? 1 : 0;
        } else {
            user.account_status = u.optInt("is_activated", u.optInt("account_status", 0));
        }
        return user;
    }

    public JSONObject toJson() {
        JSONObject o = new JSONObject();
        try {
            o.put("id", id);
            o.put("first_name", first_name);
            o.put("last_name", last_name);
            o.put("display_name", display_name);
            o.put("username", username);
            o.put("email", email);
            o.put("phone", phone);
            o.put("gender", gender);
            o.put("comm_id", comm_id);
            o.put("schooling_status", schooling_status);
            o.put("department", department);
            o.put("created_on", created_on);
            o.put("account_status", account_status);
        } catch (Exception ignored) {}
        return o;
    }

    public static User fromJson(JSONObject o) {
        User u = new User();
        if (o == null) return u;
        u.id = o.optInt("id");
        u.first_name = o.optString("first_name", "");
        u.last_name = o.optString("last_name", "");
        u.display_name = o.optString("display_name", "");
        u.username = o.optString("username", "");
        u.email = o.optString("email", "");
        u.phone = o.optString("phone", "");
        u.gender = o.optString("gender", "");
        u.comm_id = o.optInt("comm_id");
        u.schooling_status = o.optString("schooling_status", "");
        u.department = o.optString("department", "");
        u.created_on = o.optString("created_on", "");
        u.account_status = o.optInt("account_status", 0);
        return u;
    }
}
