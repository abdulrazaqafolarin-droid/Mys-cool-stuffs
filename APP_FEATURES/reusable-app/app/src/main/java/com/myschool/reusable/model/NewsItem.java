package com.myschool.reusable.model;

import org.json.JSONObject;

/** Item of GET /api/blog (data array). */
public class NewsItem {
    public String title = "";
    public String datePosted = "";
    public String url = "";

    public static NewsItem fromJson(JSONObject o) {
        NewsItem n = new NewsItem();
        n.title = o.optString("title", "");
        n.datePosted = o.optString("date_posted", "");
        n.url = o.optString("url", "");
        return n;
    }

    @Override public String toString() { return title; }
}
