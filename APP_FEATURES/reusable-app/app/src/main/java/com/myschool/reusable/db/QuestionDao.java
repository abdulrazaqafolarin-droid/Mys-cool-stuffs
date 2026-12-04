package com.myschool.reusable.db;

import android.content.ContentValues;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;

import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.model.Question;

import java.util.ArrayList;
import java.util.List;

/** Queries used by the exam runner, study mode, search and the sync worker. */
public class QuestionDao {

    private final SQLiteDatabase db;

    public QuestionDao(SQLiteDatabase db) {
        this.db = db;
    }

    public long insertOrUpdate(Question q) {
        ContentValues v = new ContentValues();
        v.put("_id", q._id);
        v.put("cat_id", q.cat_id);
        if (q.ref_id == null) v.putNull("ref_id"); else v.put("ref_id", q.ref_id);
        v.put("exam_body", q.exam_body);
        v.put("exam_year", q.exam_year);
        v.put("question", q.question);
        v.put("option_a", q.option_a);
        v.put("option_b", q.option_b);
        v.put("option_c", q.option_c);
        v.put("option_d", q.option_d);
        v.put("option_e", q.option_e);
        v.put("correct_answer", q.correct_answer);
        v.put("explanation", q.explanation);
        v.put("photo", q.photo);
        v.put("answer_photo", q.answer_photo);
        v.put("date_added", q.date_added);
        v.put("date_updated", q.date_updated);
        return db.insertWithOnConflict("questions", null, v, SQLiteDatabase.CONFLICT_REPLACE);
    }

    public int delete(int id) {
        return db.delete("questions", "_id=?", new String[]{String.valueOf(id)});
    }

    public int count() {
        Cursor c = db.rawQuery("SELECT COUNT(*) FROM questions", null);
        try { return c.moveToFirst() ? c.getInt(0) : 0; } finally { c.close(); }
    }

    public int maxId() {
        Cursor c = db.rawQuery("SELECT MAX(_id) FROM questions", null);
        try { return c.moveToFirst() && !c.isNull(0) ? c.getInt(0) : 0; } finally { c.close(); }
    }

    public long maxUpdated() {
        Cursor c = db.rawQuery("SELECT MAX(date_updated) FROM questions", null);
        try { return c.moveToFirst() && !c.isNull(0) ? c.getLong(0) : 0L; } finally { c.close(); }
    }

    /**
     * Questions for an exam subject.
     *
     * @param onlyJamb when true (non-activated account) only exam_body='jamb'
     *                 is used and the caller should shuffle the result.
     */
    public List<Question> examQuestions(int catId, int limit, String examBody,
                                        boolean random, boolean onlyJamb) {
        StringBuilder sql = new StringBuilder(
                "SELECT * FROM questions WHERE cat_id=? AND (ref_id IS NULL OR ref_id=0)");
        List<String> args = new ArrayList<>();
        args.add(String.valueOf(catId));
        if (onlyJamb) {
            sql.append(" AND exam_body=?");
            args.add(AppConfig.JAMB);
        } else if (examBody != null && !examBody.isEmpty()) {
            sql.append(" AND exam_body=?");
            args.add(examBody);
        }
        sql.append(random ? " ORDER BY RANDOM()" : " ORDER BY _id ASC");
        sql.append(" LIMIT ?");
        args.add(String.valueOf(Math.max(0, limit)));
        return query(sql.toString(), args.toArray(new String[0]));
    }

    /** Study/past-question page (5 per page in the original). */
    public List<Question> studyPage(int catId, String examBody, String examYear,
                                    int limit, int offset) {
        StringBuilder sql = new StringBuilder(
                "SELECT * FROM questions WHERE cat_id=? AND (ref_id IS NULL OR ref_id=0)");
        List<String> args = new ArrayList<>();
        args.add(String.valueOf(catId));
        if (examBody != null && !examBody.isEmpty()) {
            sql.append(" AND exam_body=?");
            args.add(examBody);
        }
        if (examYear != null && !examYear.isEmpty()) {
            sql.append(" AND exam_year=?");
            args.add(examYear);
        }
        sql.append(" ORDER BY _id ASC LIMIT ? OFFSET ?");
        args.add(String.valueOf(limit));
        args.add(String.valueOf(offset));
        return query(sql.toString(), args.toArray(new String[0]));
    }

    public int studyCount(int catId, String examBody, String examYear) {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM questions WHERE cat_id=? AND (ref_id IS NULL OR ref_id=0)");
        List<String> args = new ArrayList<>();
        args.add(String.valueOf(catId));
        if (examBody != null && !examBody.isEmpty()) { sql.append(" AND exam_body=?"); args.add(examBody); }
        if (examYear != null && !examYear.isEmpty()) { sql.append(" AND exam_year=?"); args.add(examYear); }
        Cursor c = db.rawQuery(sql.toString(), args.toArray(new String[0]));
        try { return c.moveToFirst() ? c.getInt(0) : 0; } finally { c.close(); }
    }

    public List<String> examTypes() {
        List<String> out = new ArrayList<>();
        Cursor c = db.rawQuery(
                "SELECT DISTINCT exam_body FROM questions WHERE exam_body IS NOT NULL AND exam_body<>''", null);
        try {
            while (c.moveToNext()) out.add(c.getString(0));
        } finally { c.close(); }
        return out;
    }

    public List<String> years(int catId, String examBody) {
        List<String> out = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT DISTINCT exam_year FROM questions WHERE cat_id=? AND exam_year IS NOT NULL AND exam_year<>''");
        List<String> args = new ArrayList<>();
        args.add(String.valueOf(catId));
        if (examBody != null && !examBody.isEmpty()) { sql.append(" AND exam_body=?"); args.add(examBody); }
        sql.append(" ORDER BY exam_year DESC");
        Cursor c = db.rawQuery(sql.toString(), args.toArray(new String[0]));
        try {
            while (c.moveToNext()) out.add(c.getString(0));
        } finally { c.close(); }
        return out;
    }

    public List<Question> search(String term, int limit) {
        String like = "%" + (term == null ? "" : term) + "%";
        return query("SELECT * FROM questions WHERE question LIKE ? OR option_a LIKE ? " +
                        "OR option_b LIKE ? OR option_c LIKE ? OR option_d LIKE ? OR option_e LIKE ? " +
                        "ORDER BY _id ASC LIMIT ?",
                new String[]{like, like, like, like, like, like, String.valueOf(limit)});
    }

    public Question byId(int id) {
        List<Question> list = query("SELECT * FROM questions WHERE _id=?",
                new String[]{String.valueOf(id)});
        return list.isEmpty() ? null : list.get(0);
    }

    private List<Question> query(String sql, String[] args) {
        List<Question> out = new ArrayList<>();
        Cursor c = db.rawQuery(sql, args);
        try {
            while (c.moveToNext()) out.add(Question.fromCursor(c));
        } finally { c.close(); }
        return out;
    }
}
