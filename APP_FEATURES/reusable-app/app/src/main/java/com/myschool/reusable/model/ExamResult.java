package com.myschool.reusable.model;

import org.json.JSONArray;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Payload for POST/GET /api/classroom/exam_result. */
public class ExamResult {
    public int user_id;
    public boolean is_full_exam;
    public List<Integer> subjects = new ArrayList<>();
    public List<Integer> questions = new ArrayList<>();
    public List<String> answers = new ArrayList<>();
    public int total_questions;
    public int num_attempted;
    public int num_correct;
    public long exam_total_duration; // seconds
    public long time_spent;          // seconds

    public Map<String, String> toParams() {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("tag", "exam_result");
        p.put("user_id", String.valueOf(user_id));
        p.put("is_full_exam", String.valueOf(is_full_exam));
        p.put("subjects", new JSONArray(subjects).toString());
        p.put("questions", new JSONArray(questions).toString());
        p.put("answers", new JSONArray(answers).toString());
        p.put("total_questions", String.valueOf(total_questions));
        p.put("num_attempted", String.valueOf(num_attempted));
        p.put("num_correct", String.valueOf(num_correct));
        p.put("exam_total_duration", String.valueOf(exam_total_duration));
        p.put("time_spent", String.valueOf(time_spent));
        return p;
    }
}
