package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.db.AppDatabase;
import com.myschool.reusable.db.QuestionDao;
import com.myschool.reusable.model.Question;
import com.myschool.reusable.model.Subject;

import java.util.List;

/** Study/past-question mode: filters, pagination (5 per page), search, explanations. */
public class StudyRepository {

    public static final int PAGE_SIZE = 5;

    private final AppDatabase database;
    private final QuestionDao questions;

    public StudyRepository(Context context) {
        this.database = AppDatabase.get(context);
        this.questions = database.questions();
    }

    public List<Subject> subjects() {
        return database.subjects().all();
    }

    public List<Question> page(Subject subject, String examBody, String examYear, int pageNumber) {
        int page = Math.max(1, pageNumber);
        int offset = (page - 1) * PAGE_SIZE;
        return questions.studyPage(subject._id, examBody, examYear, PAGE_SIZE, offset);
    }

    public int totalPages(Subject subject, String examBody, String examYear) {
        int total = questions.studyCount(subject._id, examBody, examYear);
        return Math.max(1, (int) Math.ceil(total / (double) PAGE_SIZE));
    }

    public int totalQuestions(Subject subject, String examBody, String examYear) {
        return questions.studyCount(subject._id, examBody, examYear);
    }

    public List<String> years(Subject subject, String examBody) {
        return questions.years(subject._id, examBody);
    }

    public List<String> examTypes() {
        return questions.examTypes();
    }

    public List<Question> search(String term, int limit) {
        return questions.search(term, limit);
    }

    public String explanation(Question q) {
        if (q == null) return "";
        String answer = q.correct_answer == null ? "" : q.correct_answer.toUpperCase();
        String text = q.explanation == null ? "" : q.explanation;
        return text + (answer.isEmpty() ? "" : "\n\nCorrect answer: " + answer);
    }
}
