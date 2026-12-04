package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.os.Bundle;
import android.widget.ArrayAdapter;
import android.widget.ListView;

import com.myschool.reusable.feature.StudyRepository;
import com.myschool.reusable.model.ExamQuestion;
import com.myschool.reusable.model.Question;

import java.util.ArrayList;
import java.util.List;

/** Per-question review with correct answer and explanation. */
public class ReviewActivity extends Activity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        final List<ExamQuestion> questions = ExamSession.getQuestions();
        if (questions == null || questions.isEmpty()) {
            Ui.toast(this, "No questions to review.");
            finish();
            return;
        }

        List<String> labels = new ArrayList<>();
        for (int i = 0; i < questions.size(); i++) {
            ExamQuestion q = questions.get(i);
            String mark = !q.isAnswered() ? "[ ]" : (q.isCorrect() ? "[OK]" : "[X]");
            labels.add(mark + " " + (i + 1) + ". " + shorten(q.question.question));
        }

        ListView list = new ListView(this);
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, labels));
        list.setOnItemClickListener(new android.widget.AdapterView.OnItemClickListener() {
            @Override public void onItemClick(android.widget.AdapterView<?> parent,
                                                android.view.View view, int position, long id) {
                show(questions.get(position));
            }
        });
        setContentView(list);
    }

    private void show(ExamQuestion examQuestion) {
        Question q = examQuestion.question;
        StringBuilder sb = new StringBuilder();
        sb.append(q.question).append("\n\n");
        String[] values = {q.option_a, q.option_b, q.option_c, q.option_d, q.option_e};
        for (int i = 0; i < values.length; i++) {
            if (values[i] == null || values[i].trim().isEmpty()) continue;
            sb.append((char) ('A' + i)).append(". ").append(values[i]).append('\n');
        }
        sb.append("\nYour answer: ");
        sb.append(examQuestion.isAnswered()
                ? String.valueOf((char) ('A' + examQuestion.userAnswerIndex)) : "none");
        sb.append("\nCorrect answer: ").append(q.correct_answer.toUpperCase());
        sb.append("\n\n").append(new StudyRepository(this).explanation(q));

        new AlertDialog.Builder(this)
                .setTitle("Question " + examQuestion.questionNumber)
                .setMessage(sb.toString())
                .setPositiveButton("Close", null)
                .show();
    }

    private static String shorten(String text) {
        if (text == null) return "";
        return text.length() > 80 ? text.substring(0, 77) + "..." : text;
    }
}
