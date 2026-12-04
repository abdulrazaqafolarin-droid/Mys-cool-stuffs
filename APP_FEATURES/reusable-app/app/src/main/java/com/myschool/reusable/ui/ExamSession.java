package com.myschool.reusable.ui;

import com.myschool.reusable.model.ExamContext;
import com.myschool.reusable.model.ExamQuestion;
import com.myschool.reusable.model.ExamResult;

import java.util.List;

/** In-process hand-off between setup, runner, result and review screens. */
public final class ExamSession {

    private static ExamContext context;
    private static ExamResult result;
    private static List<ExamQuestion> questions;

    private ExamSession() {}

    public static void setContext(ExamContext value) { context = value; }
    public static ExamContext getContext() { return context; }

    public static void setResult(ExamResult value) { result = value; }
    public static ExamResult getResult() { return result; }

    public static void setQuestions(List<ExamQuestion> value) { questions = value; }
    public static List<ExamQuestion> getQuestions() { return questions; }

    public static void clear() {
        context = null;
        result = null;
        questions = null;
    }
}
