package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Exam ranking. The API returns either a plain array or an object containing
 * the page of rows plus the current user's own ranking; both are handled.
 */
public class RankingRepository {

    /**
     * Values passed as view_option. Recovered from AppEnums$ViewOptions:
     * challenge, daily, weekly (the enum's default toString()).
     */
    public static final String CHALLENGE = "challenge";
    public static final String DAILY = "daily";
    public static final String WEEKLY = "weekly";
    public static final String DEFAULT = DAILY;

    /** In-memory page cache, mirroring RemoteDataService.EXAM_RANKING. */
    private static final Map<String, RankingPage> CACHE = new HashMap<>();

    private final Context context;

    public RankingRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public static void clearCache() {
        CACHE.clear();
    }

    public static class RankingPage {
        public final List<JSONObject> rows = new ArrayList<>();
        public JSONObject user;
        public JSONObject rawData;
        public boolean hasMore;
    }

    public RankingPage fetch(int limit, int offset) {
        return fetch(DEFAULT, limit, offset);
    }

    public RankingPage fetch(String viewOption, int limit, int offset) {
        return fetch(viewOption, limit, offset, false);
    }

    public RankingPage fetch(String viewOption, int limit, int offset, boolean forceRefresh) {
        String cacheKey = (viewOption == null ? DEFAULT : viewOption) + ":" + limit + ":" + offset;
        RankingPage cached = CACHE.get(cacheKey);
        if (cached != null && !forceRefresh) return cached;

        RankingPage page = new RankingPage();
        Map<String, String> p = new LinkedHashMap<>();
        p.put("limit", String.valueOf(limit));
        p.put("offset", String.valueOf(offset));
        p.put("view_option", viewOption == null ? DEFAULT : viewOption);
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));

        ApiResponse r = ApiClient.get(AppConfig.EXAM_RANKING, p);
        if (!r.ok) return page;

        JSONArray arr = r.dataArray();
        JSONObject data = r.dataObject();
        if (arr == null && data != null) {
            arr = firstArray(data, "ranking", "rankings", "rows", "items", "data");
            page.user = firstObject(data, "user", "user_ranking", "my_ranking", "current_user");
        }
        page.rawData = data;
        if (arr != null) {
            for (int i = 0; i < arr.length(); i++) {
                JSONObject row = arr.optJSONObject(i);
                if (row != null) page.rows.add(row);
            }
        }
        page.hasMore = page.rows.size() >= limit && limit > 0;
        if (r.ok) CACHE.put(cacheKey, page);
        return page;
    }

    private static JSONArray firstArray(JSONObject o, String... keys) {
        for (String k : keys) {
            JSONArray a = o.optJSONArray(k);
            if (a != null) return a;
        }
        return null;
    }

    private static JSONObject firstObject(JSONObject o, String... keys) {
        for (String k : keys) {
            JSONObject v = o.optJSONObject(k);
            if (v != null) return v;
        }
        return null;
    }
}
