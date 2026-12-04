package com.myschool.reusable.model;

import android.database.Cursor;

import java.util.ArrayList;
import java.util.List;

/** Row of the questions table (field names match the shipped SQLite DB and sync API). */
public class Question {
    public int _id;
    public int cat_id;
    public Integer ref_id;
    public String exam_body = "";
    public String exam_year = "";
    public String question = "";
    public String option_a = "";
    public String option_b = "";
    public String option_c = "";
    public String option_d = "";
    public String option_e = "";
    public String correct_answer = "";
    public String explanation = "";
    public String photo = "";
    public String answer_photo = "";
    public long date_added;
    public long date_updated;

    /** Only questions with a null/zero ref_id appear in exams, exactly like the APK. */
    public boolean isExamEligible() {
        return ref_id == null || ref_id == 0;
    }

    /** Options as displayed: "A. ...", "B. ...", skipping empty C/D/E. */
    public List<String> options() {
        List<String> out = new ArrayList<>();
        char label = 'A';
        String[] values = {option_a, option_b, option_c, option_d, option_e};
        for (String v : values) {
            if (v != null && !v.trim().isEmpty()) {
                out.add(label + ". " + v);
            }
            label++;
        }
        return out;
    }

    /** Raw option values without the letter prefix. */
    public List<String> rawOptions() {
        List<String> out = new ArrayList<>();
        String[] values = {option_a, option_b, option_c, option_d, option_e};
        for (String v : values) {
            if (v != null && !v.trim().isEmpty()) out.add(v);
        }
        return out;
    }

    /** 0..4 -> "a".."e"; -1 when out of range. */
    public String letterForIndex(int index) {
        return index >= 0 && index < 5 ? String.valueOf((char) ('a' + index)) : "";
    }

    public int correctIndex() {
        if (correct_answer == null || correct_answer.isEmpty()) return -1;
        char c = Character.toLowerCase(correct_answer.charAt(0));
        return c >= 'a' && c <= 'e' ? c - 'a' : -1;
    }

    public boolean isCorrect(int answerIndex) {
        return letterForIndex(answerIndex).equalsIgnoreCase(correct_answer);
    }

    public static Question fromCursor(Cursor c) {
        Question q = new Question();
        q._id = c.getInt(c.getColumnIndexOrThrow("_id"));
        q.cat_id = c.getInt(c.getColumnIndexOrThrow("cat_id"));
        int ref = c.getColumnIndex("ref_id");
        q.ref_id = (ref < 0 || c.isNull(ref)) ? null : c.getInt(ref);
        q.exam_body = str(c, "exam_body");
        q.exam_year = str(c, "exam_year");
        q.question = str(c, "question");
        q.option_a = str(c, "option_a");
        q.option_b = str(c, "option_b");
        q.option_c = str(c, "option_c");
        q.option_d = str(c, "option_d");
        q.option_e = str(c, "option_e");
        q.correct_answer = str(c, "correct_answer");
        q.explanation = str(c, "explanation");
        q.photo = str(c, "photo");
        q.answer_photo = str(c, "answer_photo");
        q.date_added = longCol(c, "date_added");
        q.date_updated = longCol(c, "date_updated");
        return q;
    }

    private static String str(Cursor c, String column) {
        int i = c.getColumnIndex(column);
        return i < 0 || c.isNull(i) ? "" : c.getString(i);
    }

    private static long longCol(Cursor c, String column) {
        int i = c.getColumnIndex(column);
        return i < 0 || c.isNull(i) ? 0 : c.getLong(i);
    }
}
