package com.myschool.reusable.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.CheckBox;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RadioButton;
import android.widget.RadioGroup;

import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.feature.ExamRepository;
import com.myschool.reusable.model.ExamContext;
import com.myschool.reusable.model.ExamQuestion;
import com.myschool.reusable.model.Subject;

import java.util.ArrayList;
import java.util.List;

/** Subject selection and mode selection (SelectSubjectActivity + ExamDetailsActivity). */
public class ExamSetupActivity extends Activity {

    private final List<CheckBox> boxes = new ArrayList<>();
    private final List<Subject> subjects = new ArrayList<>();
    private RadioGroup modes;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        SessionManager.init(getApplicationContext());

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Start exam"));
        Ui.add(root, Ui.body(this, "Choose exactly " + AppConfig.REQUIRED_SUBJECTS + " subjects."));

        ExamRepository repo = new ExamRepository(this);
        subjects.addAll(repo.subjects());
        for (Subject s : subjects) {
            CheckBox box = new CheckBox(this);
            box.setText(s.title);
            boxes.add(box);
            Ui.add(root, box);
        }

        modes = new RadioGroup(this);
        RadioButton practice = new RadioButton(this);
        practice.setText("Practice (20 English / 10 others / 35 min)");
        practice.setId(1);
        RadioButton exam = new RadioButton(this);
        exam.setText("Exam (60 English / 40 others / 2 hours)");
        exam.setId(2);
        modes.addView(practice);
        modes.addView(exam);
        modes.check(1);
        Ui.add(root, modes);

        progress = Ui.spinner(this);
        Ui.add(root, progress);
        Ui.add(root, Ui.button(this, "Start", new View.OnClickListener() {
            @Override public void onClick(View v) { start(); }
        }));

        setContentView(Ui.scroll(this, root));
    }

    private void start() {
        List<Subject> selected = new ArrayList<>();
        for (int i = 0; i < boxes.size(); i++) {
            if (boxes.get(i).isChecked()) selected.add(subjects.get(i));
        }
        if (selected.size() != AppConfig.REQUIRED_SUBJECTS) {
            Ui.toast(this, "Select exactly " + AppConfig.REQUIRED_SUBJECTS + " subjects.");
            return;
        }

        boolean fullExam = modes.getCheckedRadioButtonId() == 2;
        if (fullExam && !SessionManager.get().isAccountActivated()) {
            new android.app.AlertDialog.Builder(this)
                    .setTitle("Activation required")
                    .setMessage("Exam Mode is only allowed for accounts that have been activated. " +
                            "Order a code to activate your account.")
                    .setPositiveButton("Order code", new android.content.DialogInterface.OnClickListener() {
                        @Override public void onClick(android.content.DialogInterface d, int which) {
                            startActivity(new Intent(ExamSetupActivity.this, PaymentActivity.class));
                        }
                    })
                    .setNegativeButton("Cancel", null)
                    .show();
            return;
        }
        final ExamContext context = fullExam
                ? ExamContext.exam(selected)
                : ExamContext.practice(selected);
        context.setExamType(null);

        progress.setVisibility(View.VISIBLE);
        com.myschool.reusable.core.ApiClient.runAsync(
                new java.util.concurrent.Callable<List<ExamQuestion>>() {
                    @Override public List<ExamQuestion> call() {
                        return new ExamRepository(ExamSetupActivity.this).loadQuestions(context);
                    }
                }, new com.myschool.reusable.core.ApiClient.Callback<List<ExamQuestion>>() {
                    @Override public void onSuccess(List<ExamQuestion> questions) {
                        progress.setVisibility(View.GONE);
                        if (questions == null || questions.isEmpty()) {
                            Ui.alert(ExamSetupActivity.this, "No questions",
                                    "The question bank has no questions for that selection. Run a sync first.");
                            return;
                        }
                        context.questions = questions;
                        ExamSession.setContext(context);
                        startActivity(new Intent(ExamSetupActivity.this, ExamActivity.class));
                    }
                    @Override public void onError(Exception e) {
                        progress.setVisibility(View.GONE);
                        Ui.toast(ExamSetupActivity.this, e.getMessage());
                    }
                });
    }
}
