package com.myschool.reusable.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.feature.ExamRepository;
import com.myschool.reusable.model.ExamContext;
import com.myschool.reusable.model.ExamQuestion;
import com.myschool.reusable.model.Subject;

import java.util.ArrayList;
import java.util.List;

/** Custom/free exam builder (CustomExamActivity + CustomExamConfigFragment). */
public class CustomExamActivity extends Activity {

    private final List<CheckBox> boxes = new ArrayList<>();
    private final List<Subject> subjects = new ArrayList<>();
    private EditText perSubject;
    private EditText hours;
    private EditText minutes;
    private EditText examBody;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        SessionManager.init(getApplicationContext());

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Custom exam"));
        Ui.add(root, Ui.body(this, "Choose subjects, questions per subject and duration."));

        subjects.addAll(new ExamRepository(this).subjects());
        for (Subject s : subjects) {
            CheckBox box = new CheckBox(this);
            box.setText(s.title);
            boxes.add(box);
            Ui.add(root, box);
        }

        perSubject = Ui.input(this, "Questions per subject", android.text.InputType.TYPE_CLASS_NUMBER);
        hours = Ui.input(this, "Hours", android.text.InputType.TYPE_CLASS_NUMBER);
        minutes = Ui.input(this, "Minutes", android.text.InputType.TYPE_CLASS_NUMBER);
        examBody = Ui.input(this, "Exam body (blank = all)", android.text.InputType.TYPE_CLASS_TEXT);
        perSubject.setText("10");
        hours.setText("0");
        minutes.setText("35");
        Ui.add(root, perSubject);
        Ui.add(root, hours);
        Ui.add(root, minutes);
        Ui.add(root, examBody);

        progress = Ui.spinner(this);
        Ui.add(root, progress);
        Ui.add(root, Ui.button(this, "Start custom exam", new View.OnClickListener() {
            @Override public void onClick(View v) { start(); }
        }));

        setContentView(Ui.scroll(this, root));
    }

    private void start() {
        if (!SessionManager.get().isAccountActivated()) {
            new android.app.AlertDialog.Builder(this)
                    .setTitle("Activation required")
                    .setMessage("Your application is not activated, so you cannot use the custom exam. " +
                            "Order a code to activate your account.")
                    .setPositiveButton("Order code", new android.content.DialogInterface.OnClickListener() {
                        @Override public void onClick(android.content.DialogInterface d, int which) {
                            startActivity(new Intent(CustomExamActivity.this, PaymentActivity.class));
                        }
                    })
                    .setNegativeButton("Cancel", null)
                    .show();
            return;
        }
        List<Subject> selected = new ArrayList<>();
        for (int i = 0; i < boxes.size(); i++) {
            if (boxes.get(i).isChecked()) selected.add(subjects.get(i));
        }
        if (selected.isEmpty()) {
            Ui.toast(this, "Select at least one subject.");
            return;
        }
        int count = parseInt(perSubject.getText().toString(), 0);
        int h = parseInt(hours.getText().toString(), 0);
        int m = parseInt(minutes.getText().toString(), 0);
        int totalMinutes = h * 60 + m;
        if (count <= 0) { Ui.toast(this, "Enter questions per subject."); return; }
        if (totalMinutes <= 0) { Ui.toast(this, "Enter a valid duration."); return; }

        String body = examBody.getText().toString().trim();
        final ExamContext context = ExamContext.custom(
                selected, count, totalMinutes * 60_000L, body.isEmpty() ? null : body);

        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<List<ExamQuestion>>() {
            @Override public List<ExamQuestion> call() {
                return new ExamRepository(CustomExamActivity.this).loadQuestions(context);
            }
        }, new ApiClient.Callback<List<ExamQuestion>>() {
            @Override public void onSuccess(List<ExamQuestion> questions) {
                progress.setVisibility(View.GONE);
                if (questions == null || questions.isEmpty()) {
                    Ui.alert(CustomExamActivity.this, "No questions",
                            "No questions match that custom selection.");
                    return;
                }
                context.questions = questions;
                ExamSession.setContext(context);
                startActivity(new Intent(CustomExamActivity.this, ExamActivity.class));
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(CustomExamActivity.this, e.getMessage());
            }
        });
    }

    private static int parseInt(String s, int fallback) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return fallback; }
    }
}
