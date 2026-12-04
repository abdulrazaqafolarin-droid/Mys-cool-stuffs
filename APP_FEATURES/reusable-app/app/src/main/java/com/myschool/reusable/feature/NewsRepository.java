package com.myschool.reusable.feature;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.NotificationHelper;
import com.myschool.reusable.core.WebViewActivity;
import com.myschool.reusable.model.EventItem;
import com.myschool.reusable.model.NewsItem;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/**
 * News feed + events, with the same in-memory caching as RemoteDataService.
 * Also exposes a local-notification helper for new posts.
 */
public class NewsRepository {

    private static final String PREF = "myschool_content_cache";
    private static final String KEY_NEWS = "news";
    private static final String KEY_EVENTS = "events";

    private static List<NewsItem> memoryNews;
    private static List<EventItem> memoryEvents;

    private final Context context;

    public NewsRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public List<NewsItem> fetchNews(int limit) {
        List<NewsItem> items = fetchNewsInternal(limit);
        if (items != null) {
            memoryNews = items;
            save(KEY_NEWS, toJsonNews(items));
        }
        return items == null ? cachedNews() : items;
    }

    public List<EventItem> fetchEvents(int limit) {
        List<EventItem> items = fetchEventsInternal(limit);
        if (items != null) {
            memoryEvents = items;
            save(KEY_EVENTS, toJsonEvents(items));
        }
        return items == null ? cachedEvents() : items;
    }

    private List<NewsItem> fetchNewsInternal(int limit) {
        JSONArray arr = requestArray(AppConfig.NEWS, "latest_posts", limit);
        if (arr == null) return null;
        List<NewsItem> out = new ArrayList<>();
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o != null) out.add(NewsItem.fromJson(o));
        }
        return out;
    }

    private List<EventItem> fetchEventsInternal(int limit) {
        JSONArray arr = requestArray(AppConfig.EVENTS, "events", limit);
        if (arr == null) return null;
        List<EventItem> out = new ArrayList<>();
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o != null) out.add(EventItem.fromJson(o));
        }
        return out;
    }

    private JSONArray requestArray(String url, String tag, int limit) {
        java.util.Map<String, String> p = new java.util.LinkedHashMap<>();
        p.put("tag", tag);
        p.put("limit", String.valueOf(limit));
        ApiResponse r = ApiClient.get(url, p);
        if (!r.ok) return null;
        JSONArray arr = r.dataArray();
        if (arr == null) {
            JSONObject data = r.dataObject();
            if (data != null) {
                arr = data.optJSONArray("posts");
                if (arr == null) arr = data.optJSONArray("items");
                if (arr == null) arr = data.optJSONArray("messages");
            }
        }
        return arr;
    }

    public List<NewsItem> cachedNews() {
        if (memoryNews != null) return memoryNews;
        memoryNews = readNews();
        return memoryNews;
    }

    public List<EventItem> cachedEvents() {
        if (memoryEvents != null) return memoryEvents;
        memoryEvents = readEvents();
        return memoryEvents;
    }

    /** Opens the article in the shared web viewer (adds view_source=mobile). */
    public void openNews(Context activityContext, NewsItem item) {
        Intent i = new Intent(activityContext, WebViewActivity.class);
        i.putExtra(WebViewActivity.EXTRA_URL, item.url);
        i.putExtra(WebViewActivity.EXTRA_TITLE, item.title);
        activityContext.startActivity(i);
    }

    public void openEvent(Context activityContext, EventItem item) {
        if (item.newsUrl == null || item.newsUrl.isEmpty()) return;
        Intent i = new Intent(activityContext, WebViewActivity.class);
        i.putExtra(WebViewActivity.EXTRA_URL, item.newsUrl);
        i.putExtra(WebViewActivity.EXTRA_TITLE, item.title);
        activityContext.startActivity(i);
    }

    /** Raises a local notification for a newly seen article. */
    public void notifyNews(NewsItem item) {
        Intent i = new Intent(context, WebViewActivity.class);
        i.putExtra(WebViewActivity.EXTRA_URL, item.url);
        i.putExtra(WebViewActivity.EXTRA_TITLE, item.title);
        NotificationHelper.show(context, item.title.hashCode(), NotificationHelper.CHANNEL_NEWS,
                "MySchool news", item.title, i, android.R.drawable.ic_dialog_info);
    }

    // ------------------------------------------------------------- cache

    private SharedPreferences prefs() {
        return context.getSharedPreferences(PREF, Context.MODE_PRIVATE);
    }

    private void save(String key, JSONArray arr) {
        prefs().edit().putString(key, arr.toString()).apply();
    }

    private List<NewsItem> readNews() {
        List<NewsItem> out = new ArrayList<>();
        try {
            JSONArray arr = new JSONArray(prefs().getString(KEY_NEWS, "[]"));
            for (int i = 0; i < arr.length(); i++) out.add(NewsItem.fromJson(arr.getJSONObject(i)));
        } catch (Exception ignored) {}
        return out;
    }

    private List<EventItem> readEvents() {
        List<EventItem> out = new ArrayList<>();
        try {
            JSONArray arr = new JSONArray(prefs().getString(KEY_EVENTS, "[]"));
            for (int i = 0; i < arr.length(); i++) out.add(EventItem.fromJson(arr.getJSONObject(i)));
        } catch (Exception ignored) {}
        return out;
    }

    private static JSONArray toJsonNews(List<NewsItem> items) {
        JSONArray arr = new JSONArray();
        for (NewsItem n : items) {
            JSONObject o = new JSONObject();
            try {
                o.put("title", n.title);
                o.put("date_posted", n.datePosted);
                o.put("url", n.url);
                arr.put(o);
            } catch (Exception ignored) {}
        }
        return arr;
    }

    private static JSONArray toJsonEvents(List<EventItem> items) {
        JSONArray arr = new JSONArray();
        for (EventItem e : items) {
            JSONObject o = new JSONObject();
            try {
                o.put("title", e.title);
                o.put("event_date", e.eventDate);
                o.put("news_url", e.newsUrl);
                arr.put(o);
            } catch (Exception ignored) {}
        }
        return arr;
    }
}
