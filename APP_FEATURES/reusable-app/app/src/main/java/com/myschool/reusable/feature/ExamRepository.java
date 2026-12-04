package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.db.AppDatabase;
import com.myschool.reusable.model.ExamContext;
import com.myschool.reusable.model.ExamQuestion;
import com.myschool.reusable.model.ExamResult;
import com.myschool.reusable.model.ExamSubject;
import com.myschool.reusable.model.Question;
import com.myschool.reusable.model.Subject;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/** Question loading and result posting for the CBT exam module. */
public class ExamRepository {

    private final Context context;
    private final AppDatabase database;

    public ExamRepository(Context context) {
        this.context = context.getApplicationContext();
        this.database = AppDatabase.get(context);
    }

    public List<Subject> subjects() {
        return database.subjects().all();
    }

    /**
     * Reproduces LoadQuestionTask:
     *  - activated: random order, optional exam_body filter
     *  - not activated: only JAMB questions, loaded by id then shuffled
     *  - ref_id null/0 only, limited per subject.
     */
    public List<ExamQuestion> loadQuestions(ExamContext examContext) {
        boolean activated = SessionManager.get().isAccountActivated();
        List<ExamQuestion> result = new ArrayList<>();
        int number = 0;
        for (ExamSubject selected : examContext.selectedSubjects) {
            if (selected == null || selected.subject == null) continue;
            List<Question> loaded = database.questions().examQuestions(
                    selected.subject._id,
                    selected.limit,
                    examContext.examType,
                    activated,
                    !activated);
            if (!activated) Collections.shuffle(loaded);
            for (Question q : loaded) {
                number++;
                result.add(new ExamQuestion(q, number));
            }
        }
        return result;
    }

    public ApiResponse postResult(ExamResult result) {
        result.user_id = SessionManager.get().getUserId();
        return ApiClient.get(AppConfig.EXAM_RESULT, result.toParams());
    }

    /** Convenience for the two standard modes. */
    public ExamContext practiceExam(List<Subject> subjects) {
        return ExamContext.practice(subjects);
    }

    public ExamContext fullExam(List<Subject> subjects) {
        return ExamContext.exam(subjects);
    }

    /** Custom/free exam: choose questions per subject, duration and exam body. */
    public ExamContext customExam(List<Subject> subjects, int questionsPerSubject,
                                  long durationMs, String examType) {
        return ExamContext.custom(subjects, questionsPerSubject, durationMs, examType);
    }
}
