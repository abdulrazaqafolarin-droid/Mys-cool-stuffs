package com.myschool.reusable.feature;

import android.content.ContentValues;
import android.content.Context;
import android.content.SharedPreferences;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.db.AppDatabase;
import com.myschool.reusable.db.QuestionDao;
import com.myschool.reusable.model.Question;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Offline question-bank synchronisation, faithful to QuestionSynchronizerTask:
 * deleted -> new -> updated -> references, each paged at 500 rows.
 */
public class QuestionSyncRepository {

    private static final int PAGE = 500;

    private final Context context;
    private final AppDatabase database;

    public QuestionSyncRepository(Context context) {
        this.context = context.getApplicationContext();
        this.database = AppDatabase.get(context);
    }

    public static class SyncResult {
        public boolean ok;
        public String message = "";
        public int deleted;
        public int added;
        public int updated;
        public int references;
        public long serverTime;
    }

    public SyncResult sync() {
        SyncResult result = new SyncResult();
        SharedPreferences prefs = context.getSharedPreferences(AppConfig.PREF_SYNC, Context.MODE_PRIVATE);
        long lastSync = prefs.getLong(AppConfig.PREF_LAST_SYNC, 0L);

        String serverTime;
        try {
            serverTime = ApiClient.getRaw(AppConfig.SERVER_TIME, null);
        } catch (Exception e) {
            result.message = "No internet connection.";
            return result;
        }
        if (serverTime == null || serverTime.trim().isEmpty()) {
            result.message = "No internet connection.";
            return result;
        }

        try {
            result.deleted = deleteQuestions(lastSync);
            result.added = newQuestions();
            result.updated = updateQuestions(lastSync);
            result.references = updateQuestionRefs();
            result.serverTime = parseLong(serverTime.trim(), System.currentTimeMillis() / 1000L);
            prefs.edit().putLong(AppConfig.PREF_LAST_SYNC, result.serverTime).apply();
            result.ok = true;
        } catch (Exception e) {
            result.message = e.getMessage() == null ? "Sync failed." : e.getMessage();
        }
        return result;
    }

    private int deleteQuestions(long lastSync) throws Exception {
        if (lastSync <= 0) return 0;
        Map<String, String> p = new LinkedHashMap<>();
        p.put("delete_date", String.valueOf(lastSync));
        Integer total = count(AppConfig.DELETED_QUESTION, p);
        if (total == null) throw new Exception("Could not retrieve the total deleted questions.");
        int done = 0;
        for (int offset = 0; offset < total; offset += PAGE) {
            p.put("limit", String.valueOf(PAGE));
            p.put("offset", String.valueOf(offset));
            JSONArray rows = data(AppConfig.DELETED_QUESTION, p);
            if (rows == null) break;
            for (int i = 0; i < rows.length(); i++) {
                JSONObject row = rows.optJSONObject(i);
                if (row == null) continue;
                database.questions().delete(row.optInt("q_id"));
                done++;
            }
        }
        return done;
    }

    private int newQuestions() throws Exception {
        QuestionDao dao = database.questions();
        int maxId = dao.maxId(); // 0 on a fresh install: fetch the full bank
        Map<String, String> p = new LinkedHashMap<>();
        p.put("from_id", String.valueOf(maxId));
        Integer total = count(AppConfig.NEW_QUESTION, p);
        if (total == null) throw new Exception("Could not retrieve the total new questions.");
        int done = 0;
        for (int offset = 0; offset < total; offset += PAGE) {
            p.put("limit", String.valueOf(PAGE));
            p.put("offset", String.valueOf(offset));
            JSONArray rows = data(AppConfig.NEW_QUESTION, p);
            if (rows == null) break;
            done += storeQuestions(rows);
        }
        return done;
    }

    private int updateQuestions(long lastSync) throws Exception {
        QuestionDao dao = database.questions();
        long maxUpdated = dao.maxUpdated();
        if (maxUpdated == 0) maxUpdated = lastSync;
        if (maxUpdated <= 0) return 0;
        Map<String, String> p = new LinkedHashMap<>();
        p.put("update_date", String.valueOf(maxUpdated));
        Integer total = count(AppConfig.UPDATED_QUESTION, p);
        if (total == null) throw new Exception("Could not retrieve the total updated questions.");
        int done = 0;
        for (int offset = 0; offset < total; offset += PAGE) {
            p.put("limit", String.valueOf(PAGE));
            p.put("offset", String.valueOf(offset));
            JSONArray rows = data(AppConfig.UPDATED_QUESTION, p);
            if (rows == null) break;
            done += storeQuestions(rows);
        }
        return done;
    }

    private int updateQuestionRefs() throws Exception {
        long maxRef = maxRefUpdate();
        if (maxRef <= 0) return 0;
        Map<String, String> p = new LinkedHashMap<>();
        p.put("last_update_date", String.valueOf(maxRef));
        Integer total = count(AppConfig.UPDATED_QUESTION_REF, p);
        if (total == null) throw new Exception("Could not retrieve the total question refs.");
        int done = 0;
        SQLiteDatabase db = database.getWritableDatabase();
        for (int offset = 0; offset < total; offset += PAGE) {
            p.put("limit", String.valueOf(PAGE));
            p.put("offset", String.valueOf(offset));
            JSONArray rows = data(AppConfig.UPDATED_QUESTION_REF, p);
            if (rows == null) break;
            for (int i = 0; i < rows.length(); i++) {
                JSONObject row = rows.optJSONObject(i);
                if (row == null) continue;
                ContentValues v = new ContentValues();
                v.put("id", row.optInt("id"));
                v.put("content", row.optString("content"));
                v.put("update_date", row.optLong("update_date"));
                db.insertWithOnConflict("question_ref", null, v, SQLiteDatabase.CONFLICT_REPLACE);
                done++;
            }
        }
        return done;
    }

    private int storeQuestions(JSONArray rows) {
        QuestionDao dao = database.questions();
        int done = 0;
        for (int i = 0; i < rows.length(); i++) {
            JSONObject o = rows.optJSONObject(i);
            if (o == null) continue;
            dao.insertOrUpdate(parse(o));
            done++;
        }
        return done;
    }

    public static Question parse(JSONObject o) {
        Question q = new Question();
        q._id = o.optInt("id", o.optInt("_id"));
        q.cat_id = o.optInt("cat_id");
        if (o.has("ref_id") && !o.isNull("ref_id")) q.ref_id = o.optInt("ref_id");
        q.exam_body = o.optString("exam_body", "");
        q.exam_year = o.optString("exam_year", "");
        q.question = o.optString("question", "");
        q.option_a = o.optString("option_a", "");
        q.option_b = o.optString("option_b", "");
        q.option_c = o.optString("option_c", "");
        q.option_d = o.optString("option_d", "");
        q.option_e = o.optString("option_e", "");
        q.correct_answer = o.optString("correct_answer", "");
        q.explanation = o.optString("explanation", "");
        q.photo = o.optString("photo", "");
        q.answer_photo = o.optString("answer_photo", "");
        q.date_added = o.optLong("date_added");
        q.date_updated = o.optLong("date_updated");
        return q;
    }

    // ------------------------------------------------------------- helpers

    private Integer count(String url, Map<String, String> params) {
        try {
            String raw = ApiClient.getRaw(url + "/count", params);
            return Integer.parseInt(raw.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private JSONArray data(String url, Map<String, String> params) {
        ApiResponse r = ApiClient.get(url, params);
        return r.ok ? r.dataArray() : null;
    }

    private long maxRefUpdate() {
        Cursor c = database.getReadableDatabase()
                .rawQuery("SELECT MAX(update_date) FROM question_ref", null);
        try { return c.moveToFirst() && !c.isNull(0) ? c.getLong(0) : 0L; } finally { c.close(); }
    }

    private static long parseLong(String s, long fallback) {
        try { return Long.parseLong(s); } catch (Exception e) { return fallback; }
    }

    public long lastSync() {
        return context.getSharedPreferences(AppConfig.PREF_SYNC, Context.MODE_PRIVATE)
                .getLong(AppConfig.PREF_LAST_SYNC, 0L);
    }
}
