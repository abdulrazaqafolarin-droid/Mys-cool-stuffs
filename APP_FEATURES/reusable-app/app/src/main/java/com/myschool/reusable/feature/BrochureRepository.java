package com.myschool.reusable.feature;

import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.db.AppDatabase;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/**
 * Brochure: faculties and courses. Prefers the offline copies shipped in the
 * question bank (faculty_info / course_info) and can refresh from the API.
 */
public class BrochureRepository {

    private final AppDatabase database;

    public BrochureRepository(Context context) {
        this.database = AppDatabase.get(context);
    }

    public static class Brochure {
        public final List<JSONObject> faculties = new ArrayList<>();
        public final List<JSONObject> courses = new ArrayList<>();
        public JSONObject raw;
        public boolean fromNetwork;
    }

    public Brochure fetch() {
        Brochure b = new Brochure();
        ApiResponse r = ApiClient.get(AppConfig.BROCHURE, null);
        if (!r.ok) {
            b.faculties.addAll(facultiesFromDb());
            b.courses.addAll(coursesFromDb(0));
            return b;
        }
        JSONArray arr = r.dataArray();
        JSONObject data = r.dataObject();
        if (arr != null) {
            addAll(b.faculties, arr);
        } else if (data != null) {
            b.raw = data;
            addAll(b.faculties, data.optJSONArray("faculties"));
            addAll(b.courses, data.optJSONArray("courses"));
        }
        b.fromNetwork = true;
        if (b.faculties.isEmpty()) b.faculties.addAll(facultiesFromDb());
        if (b.courses.isEmpty()) b.courses.addAll(coursesFromDb(0));
        return b;
    }

    public List<JSONObject> facultiesFromDb() {
        List<JSONObject> out = new ArrayList<>();
        SQLiteDatabase db = database.getReadableDatabase();
        Cursor c = db.rawQuery("SELECT _id, title, slug, code FROM faculty_info ORDER BY title ASC", null);
        try {
            while (c.moveToNext()) {
                JSONObject o = new JSONObject();
                try {
                    o.put("id", c.getInt(0));
                    o.put("title", c.getString(1));
                    o.put("slug", c.getString(2));
                    o.put("code", c.getString(3));
                } catch (Exception ignored) {}
                out.add(o);
            }
        } finally { c.close(); }
        return out;
    }

    public List<JSONObject> coursesFromDb(int facultyId) {
        List<JSONObject> out = new ArrayList<>();
        SQLiteDatabase db = database.getReadableDatabase();
        Cursor c;
        if (facultyId > 0) {
            c = db.rawQuery("SELECT id, title, faculty_id, slug FROM course_info " +
                    "WHERE faculty_id=? ORDER BY title ASC", new String[]{String.valueOf(facultyId)});
        } else {
            c = db.rawQuery("SELECT id, title, faculty_id, slug FROM course_info ORDER BY title ASC", null);
        }
        try {
            while (c.moveToNext()) {
                JSONObject o = new JSONObject();
                try {
                    o.put("id", c.getInt(0));
                    o.put("title", c.getString(1));
                    o.put("faculty_id", c.getInt(2));
                    o.put("slug", c.getString(3));
                } catch (Exception ignored) {}
                out.add(o);
            }
        } finally { c.close(); }
        return out;
    }

    public List<JSONObject> coursesForFaculty(int facultyId) {
        return coursesFromDb(facultyId);
    }

    private static void addAll(List<JSONObject> target, JSONArray arr) {
        if (arr == null) return;
        for (int i = 0; i < arr.length(); i++) {
            JSONObject o = arr.optJSONObject(i);
            if (o != null) target.add(o);
        }
    }
}
