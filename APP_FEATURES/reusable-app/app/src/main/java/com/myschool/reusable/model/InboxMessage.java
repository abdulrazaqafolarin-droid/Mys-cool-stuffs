package com.myschool.reusable.model;

import org.json.JSONObject;

/** Inbox/sent message or thread entry. */
public class InboxMessage {
    public int id;
    public String subject = "";
    public String message = "";
    public String sender = "";
    public String date = "";
    public boolean isSystem;
    public String status = "";
    public boolean showActionMenu = true;

    public static InboxMessage fromJson(JSONObject o) {
        InboxMessage m = new InboxMessage();
        if (o == null) return m;
        m.id = o.optInt("id");
        m.subject = o.optString("subject", "");
        m.message = o.optString("message", o.optString("body", ""));
        m.sender = o.optString("sender", o.optString("from", o.optString("username", "")));
        m.date = o.optString("date", o.optString("created_at", o.optString("created_on", "")));
        m.isSystem = o.optBoolean("is_system", false);
        m.status = o.optString("status", "");
        return m;
    }

    @Override public String toString() {
        return subject == null || subject.isEmpty() ? message : subject;
    }
}
