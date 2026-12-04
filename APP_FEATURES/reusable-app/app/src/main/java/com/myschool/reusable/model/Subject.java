package com.myschool.reusable.model;

import android.database.Cursor;

/** Row of question_categories (a subject). */
public class Subject {
    public int _id;
    public String title = "";
    public String short_title = "";
    public String description = "";
    public String slug = "";

    public static Subject fromCursor(Cursor c) {
        Subject s = new Subject();
        s._id = c.getInt(c.getColumnIndexOrThrow("_id"));
        s.title = c.getString(c.getColumnIndexOrThrow("title"));
        s.short_title = c.getString(c.getColumnIndexOrThrow("short_title"));
        int d = c.getColumnIndex("description");
        if (d >= 0) s.description = c.getString(d);
        s.slug = c.getString(c.getColumnIndexOrThrow("slug"));
        return s;
    }

    @Override public String toString() {
        return title;
    }
}
