package com.myschool.reusable.feature;

import android.os.SystemClock;

import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.model.ExamContext;
import com.myschool.reusable.model.ExamQuestion;
import com.myschool.reusable.model.ExamResult;
import com.myschool.reusable.model.ExamSubject;
import com.myschool.reusable.model.Question;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Pure exam-session engine (no UI): navigation, answer capture, countdown and
 * JAMB scoring. The Activity only renders current() and calls the navigation
 * methods.
 */
public class ExamEngine {

    private final ExamContext context;
    private final List<ExamQuestion> questions;
    private final long durationMs;
    private final long startedAt;
    private int index;
    private boolean finished;

    public ExamEngine(ExamContext context) {
        this.context = context;
        this.questions = context.questions == null ? new ArrayList<ExamQuestion>() : context.questions;
        this.durationMs = context.duration;
        this.startedAt = SystemClock.elapsedRealtime();
    }

    public List<ExamQuestion> questions() { return questions; }

    public int currentIndex() { return index; }

    public ExamQuestion current() {
        return index >= 0 && index < questions.size() ? questions.get(index) : null;
    }

    public boolean hasNext() { return index < questions.size() - 1; }

    public boolean hasPrevious() { return index > 0; }

    public boolean next() {
        if (!hasNext()) return false;
        index++;
        return true;
    }

    public boolean previous() {
        if (!hasPrevious()) return false;
        index--;
        return true;
    }

    public void goTo(int position) {
        if (position >= 0 && position < questions.size()) index = position;
    }

    /** Stores the answer for the current question. */
    public void select(int answerIndex) {
        ExamQuestion q = current();
        if (q == null) return;
        q.userAnswerIndex = answerIndex;
        context.userAnswers.put(index, answerIndex);
    }

    public int selectedAnswer() {
        ExamQuestion q = current();
        return q == null ? -1 : q.userAnswerIndex;
    }

    public boolean isAnswered(int position) {
        return position >= 0 && position < questions.size() && questions.get(position).isAnswered();
    }

    public long remainingMs() {
        long elapsed = SystemClock.elapsedRealtime() - startedAt;
        return Math.max(0, durationMs - elapsed);
    }

    public long timeSpentMs() {
        return Math.min(durationMs, SystemClock.elapsedRealtime() - startedAt);
    }

    public boolean isTimeUp() { return remainingMs() <= 0; }

    public boolean isFinished() { return finished; }

    public void finish() {
        finished = true;
        context.setExamData(questions, context.userAnswers, timeSpentMs());
    }

    public static class Score {
        public int total;
        public int attempted;
        public int correct;
        public int wrong;
        public int skipped;
        public long jambScore;
        public int percentage;
        public boolean passed; // original highlights >= 200 green
    }

    public Score score() {
        Score s = new Score();
        s.total = questions.size();
        s.attempted = context.userAnswers.size();
        for (ExamQuestion q : questions) {
            if (q.isAnswered()) {
                if (q.isCorrect()) s.correct++;
                else s.wrong++;
            }
        }
        s.skipped = s.total - s.attempted;
        s.jambScore = s.total == 0 ? 0 : Math.round(((double) s.correct / s.total) * AppConfig.JAMB_MAX_SCORE);
        s.percentage = (int) ((s.jambScore / (double) AppConfig.JAMB_MAX_SCORE) * 100);
        s.passed = s.jambScore >= 200;
        return s;
    }

    /** Builds the exact payload posted by PostExamResultTask. */
    public ExamResult toResult() {
        ExamResult r = new ExamResult();
        Score s = score();
        r.user_id = com.myschool.reusable.core.SessionManager.get().getUserId();
        r.is_full_exam = s.total > 50;
        r.subjects = new ArrayList<>();
        for (ExamSubject es : context.selectedSubjects) {
            if (es.subject != null) r.subjects.add(es.subject._id);
        }
        r.questions = new ArrayList<>();
        r.answers = new ArrayList<>();
        for (Map.Entry<Integer, Integer> e : context.userAnswers.entrySet()) {
            ExamQuestion q = questions.get(e.getKey());
            if (q == null) continue;
            r.questions.add(q.question._id);
            r.answers.add(q.question.letterForIndex(e.getValue()));
        }
        r.total_questions = s.total;
        r.num_attempted = s.attempted;
        r.num_correct = s.correct;
        r.exam_total_duration = durationMs / 1000L;
        r.time_spent = timeSpentMs() / 1000L;
        return r;
    }

    /** Answer map keyed by question index (used by the palette). */
    public Map<Integer, Integer> answerMap() {
        return new LinkedHashMap<>(context.userAnswers);
    }

    public Question questionAt(int position) {
        return position >= 0 && position < questions.size() ? questions.get(position).question : null;
    }
}
