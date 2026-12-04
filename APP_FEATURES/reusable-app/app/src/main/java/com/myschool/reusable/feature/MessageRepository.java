package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.model.InboxMessage;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Private messaging: inbox, thread, reply, compose, sent, contacts, delete/status. */
public class MessageRepository {

    private final Context context;

    public MessageRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    private int uid() {
        return SessionManager.get().getUserId();
    }

    public List<InboxMessage> inbox(int limit, int offset, String status) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("limit", String.valueOf(limit));
        p.put("offset", String.valueOf(offset));
        p.put("user_id", String.valueOf(uid()));
        if (status != null && !status.isEmpty()) p.put("status", status);
        return parseMessages(ApiClient.get(AppConfig.PM_INBOX, p), "messages");
    }

    public List<InboxMessage> sent(int limit, int offset) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("limit", String.valueOf(limit));
        p.put("offset", String.valueOf(offset));
        p.put("user_id", String.valueOf(uid()));
        return parseMessages(ApiClient.get(AppConfig.PM_SENT, p), "messages");
    }

    public List<InboxMessage> inboxThread(int messageId) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("message_id", String.valueOf(messageId));
        p.put("user_id", String.valueOf(uid()));
        return parseMessages(ApiClient.get(AppConfig.PM_VIEW_INBOX, p), "thread_messages");
    }

    public List<InboxMessage> sentThread(int messageId) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("message_id", String.valueOf(messageId));
        p.put("user_id", String.valueOf(uid()));
        return parseMessages(ApiClient.get(AppConfig.PM_VIEW_SENT, p), "thread_messages");
    }

    public ApiResponse reply(int messageId, String message) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("message_id", String.valueOf(messageId));
        p.put("message", message);
        p.put("user_id", String.valueOf(uid()));
        return ApiClient.get(AppConfig.PM_REPLY, p);
    }

    public ApiResponse compose(String username, String subject, String message) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("username", username);
        p.put("subject", subject);
        p.put("message", message);
        p.put("user_id", String.valueOf(uid()));
        return ApiClient.get(AppConfig.PM_COMPOSE, p);
    }

    /** username -> display name, from data.list. */
    public Map<String, String> contacts() {
        Map<String, String> out = new LinkedHashMap<>();
        Map<String, String> p = new LinkedHashMap<>();
        p.put("user_id", String.valueOf(uid()));
        ApiResponse r = ApiClient.get(AppConfig.PM_CONTACTS, p);
        if (!r.ok) return out;
        JSONObject data = r.dataObject();
        if (data == null) return out;
        JSONObject list = data.optJSONObject("list");
        if (list != null) {
            Iterator<String> keys = list.keys();
            while (keys.hasNext()) {
                String key = keys.next();
                out.put(key, list.optString(key, key));
            }
        } else {
            JSONArray arr = data.optJSONArray("list");
            if (arr != null) {
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject o = arr.optJSONObject(i);
                    if (o == null) continue;
                    String key = o.optString("username", o.optString("id", ""));
                    out.put(key, o.optString("name", key));
                }
            }
        }
        return out;
    }

    public ApiResponse deleteInbox(int messageId) {
        return delete(AppConfig.PM_DELETE_INBOX, messageId);
    }

    public ApiResponse deleteSent(int messageId) {
        return delete(AppConfig.PM_DELETE_SENT, messageId);
    }

    private ApiResponse delete(String url, int messageId) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("message_id", String.valueOf(messageId));
        p.put("user_id", String.valueOf(uid()));
        return ApiClient.get(url, p);
    }

    public ApiResponse changeStatus(int messageId, String status) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("message_id", String.valueOf(messageId));
        p.put("user_id", String.valueOf(uid()));
        p.put("status", status);
        return ApiClient.get(AppConfig.PM_CHANGE_STATUS, p);
    }

    private List<InboxMessage> parseMessages(ApiResponse r, String arrayKey) {
        List<InboxMessage> out = new ArrayList<>();
        if (!r.ok) return out;
        JSONObject data = r.dataObject();
        JSONArray arr = data == null ? null : data.optJSONArray(arrayKey);
        if (arr == null && data != null) arr = data.optJSONArray("messages");
        if (arr == null) return out;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o != null) out.add(InboxMessage.fromJson(o));
        }
        return out;
    }
}
