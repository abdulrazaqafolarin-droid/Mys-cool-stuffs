package com.myschool.reusable.db;

import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;

import com.myschool.reusable.model.Subject;

import java.util.ArrayList;
import java.util.List;

/** Reads question_categories (subjects). */
public class SubjectDao {

    private final SQLiteDatabase db;

    public SubjectDao(SQLiteDatabase db) {
        this.db = db;
    }

    public List<Subject> all() {
        List<Subject> out = new ArrayList<>();
        Cursor c = db.rawQuery("SELECT * FROM question_categories ORDER BY title ASC", null);
        try {
            while (c.moveToNext()) out.add(Subject.fromCursor(c));
        } finally { c.close(); }
        return out;
    }

    public Subject byId(int id) {
        Cursor c = db.rawQuery("SELECT * FROM question_categories WHERE _id=?",
                new String[]{String.valueOf(id)});
        try {
            return c.moveToFirst() ? Subject.fromCursor(c) : null;
        } finally { c.close(); }
    }

    public int count() {
        Cursor c = db.rawQuery("SELECT COUNT(*) FROM question_categories", null);
        try { return c.moveToFirst() ? c.getInt(0) : 0; } finally { c.close(); }
    }
}
