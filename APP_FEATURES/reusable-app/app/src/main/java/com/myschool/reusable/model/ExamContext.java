package com.myschool.reusable.model;

import com.myschool.reusable.core.AppConfig;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Exam session state (replaces ExamContext / JambExamContext / FreeTestContext). */
public class ExamContext {

    public final List<ExamSubject> selectedSubjects = new ArrayList<>();
    public List<ExamQuestion> questions = new ArrayList<>();
    public Map<Integer, Integer> userAnswers = new LinkedHashMap<>();
    public long duration;
    public long timeSpent;
    public String examType;

    public ExamContext() {}

    public ExamContext(List<Subject> subjects) {
        if (subjects != null) {
            for (Subject s : subjects) selectedSubjects.add(new ExamSubject(s, 0));
        }
    }

    /** JAMB mode: English gets one limit, every other subject gets another. */
    public static ExamContext jamb(List<Subject> subjects, int englishQuestions,
                                   int otherQuestions, long durationMs) {
        ExamContext c = new ExamContext();
        if (subjects != null) {
            for (Subject s : subjects) {
                boolean english = s._id == AppConfig.ENGLISH_SUBJECT_ID
                        || (s.title != null && s.title.toLowerCase().contains("english"));
                c.selectedSubjects.add(new ExamSubject(s, english ? englishQuestions : otherQuestions));
            }
        }
        c.duration = durationMs;
        // examType stays null (all bodies) until the UI selects JAMB/WAEC.
        return c;
    }

    /** Practice mode = 20 English / 10 others / 35 minutes. */
    public static ExamContext practice(List<Subject> subjects) {
        return jamb(subjects, AppConfig.PRACTICE_ENGLISH_QUESTIONS,
                AppConfig.PRACTICE_OTHER_QUESTIONS, AppConfig.PRACTICE_DURATION_MS);
    }

    /** Exam mode = 60 English / 40 others / 2 hours. */
    public static ExamContext exam(List<Subject> subjects) {
        return jamb(subjects, AppConfig.EXAM_ENGLISH_QUESTIONS,
                AppConfig.EXAM_OTHER_QUESTIONS, AppConfig.EXAM_DURATION_MS);
    }

    /**
     * Custom/free exam: the same limit for each chosen subject, a caller-chosen
     * duration and optional exam-body filter (CustomExamActivity).
     */
    public static ExamContext custom(List<Subject> subjects, int questionsPerSubject,
                                     long durationMs, String examType) {
        ExamContext c = new ExamContext();
        if (subjects != null) {
            for (Subject s : subjects) {
                c.selectedSubjects.add(new ExamSubject(s, Math.max(0, questionsPerSubject)));
            }
        }
        c.duration = durationMs;
        c.examType = examType;
        return c;
    }

    /** Custom exam with per-subject limits already prepared. */
    public static ExamContext custom(List<ExamSubject> selectedSubjects,
                                     long durationMs, String examType) {
        ExamContext c = new ExamContext();
        if (selectedSubjects != null) {
            for (ExamSubject s : selectedSubjects) {
                if (s != null) c.selectedSubjects.add(s);
            }
        }
        c.duration = durationMs;
        c.examType = examType;
        return c;
    }

    public int getTotalQuestions() {
        int total = 0;
        for (ExamSubject s : selectedSubjects) total += s.limit;
        return total;
    }

    public List<Subject> subjects() {
        List<Subject> out = new ArrayList<>();
        for (ExamSubject s : selectedSubjects) out.add(s.subject);
        return out;
    }

    public void setExamData(List<ExamQuestion> questions, Map<Integer, Integer> answers, long timeSpent) {
        this.questions = questions;
        this.userAnswers = answers;
        this.timeSpent = timeSpent;
    }

    /** Sets the exam body filter (e.g. "jamb" / "waec"); null means all. */
    public void setExamType(String examType) {
        this.examType = examType;
    }
}
