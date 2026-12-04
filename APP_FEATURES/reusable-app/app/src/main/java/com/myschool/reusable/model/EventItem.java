package com.myschool.reusable.model;

import org.json.JSONObject;

/** Item of GET /api/events (data array). */
public class EventItem {
    public String title = "";
    public String eventDate = "";
    public String newsUrl = "";

    public static EventItem fromJson(JSONObject o) {
        EventItem e = new EventItem();
        e.title = o.optString("title", "");
        e.eventDate = o.optString("event_date", "");
        e.newsUrl = o.optString("news_url", "");
        return e;
    }

    @Override public String toString() { return title; }
}
