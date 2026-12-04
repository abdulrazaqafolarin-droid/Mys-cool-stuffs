package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.graphics.Bitmap;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.TextView;

import com.myschool.reusable.feature.ExamEngine;
import com.myschool.reusable.feature.ImageRepository;
import com.myschool.reusable.model.ExamContext;
import com.myschool.reusable.model.ExamQuestion;
import com.myschool.reusable.model.ExamResult;
import com.myschool.reusable.model.Question;

/** Exam runner: timer, question navigation, answer sheet and submit. */
public class ExamActivity extends Activity {

    private ExamEngine engine;
    private TextView counter;
    private TextView timer;
    private TextView questionText;
    private ImageView questionImage;
    private RadioGroup options;
    private boolean suppress;

    private final Handler handler = new Handler(Looper.getMainLooper());
    private final Runnable tick = new Runnable() {
        @Override public void run() {
            updateTimer();
            if (engine != null && engine.isTimeUp()) {
                submit(true);
            } else {
                handler.postDelayed(this, 1000);
            }
        }
    };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        ExamContext context = ExamSession.getContext();
        if (context == null || context.questions == null || context.questions.isEmpty()) {
            Ui.toast(this, "No exam in progress.");
            finish();
            return;
        }
        engine = new ExamEngine(context);

        LinearLayout root = Ui.column(this);
        counter = Ui.body(this, "");
        timer = Ui.body(this, "");
        questionText = Ui.body(this, "");
        questionImage = new ImageView(this);
        questionImage.setAdjustViewBounds(true);
        options = new RadioGroup(this);

        Ui.add(root, counter);
        Ui.add(root, timer);
        Ui.add(root, questionText);
        Ui.add(root, questionImage);
        Ui.add(root, options);

        LinearLayout nav = new LinearLayout(this);
        nav.setOrientation(LinearLayout.HORIZONTAL);
        nav.addView(Ui.button(this, "Previous", new View.OnClickListener() {
            @Override public void onClick(View v) { if (engine.previous()) load(); }
        }), new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1));
        nav.addView(Ui.button(this, "Next", new View.OnClickListener() {
            @Override public void onClick(View v) { if (engine.next()) load(); }
        }), new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1));
        Ui.add(root, nav);

        Ui.add(root, Ui.button(this, "Question list", new View.OnClickListener() {
            @Override public void onClick(View v) { questionList(); }
        }));
        Ui.add(root, Ui.button(this, "Submit", new View.OnClickListener() {
            @Override public void onClick(View v) { confirmSubmit(); }
        }));

        options.setOnCheckedChangeListener(new RadioGroup.OnCheckedChangeListener() {
            @Override public void onCheckedChanged(RadioGroup group, int checkedId) {
                if (suppress) return;
                View v = group.findViewById(checkedId);
                if (v != null && v.getTag() instanceof Integer) {
                    engine.select((Integer) v.getTag());
                }
            }
        });

        setContentView(Ui.scroll(this, root));
        load();
        handler.post(tick);
    }

    private void load() {
        ExamQuestion current = engine.current();
        if (current == null) return;
        counter.setText("Question " + (engine.currentIndex() + 1) + " of " + engine.questions().size());
        questionText.setText(current.question.question);

        Bitmap image = new ImageRepository(this).questionImage(current.question);
        if (image != null) {
            questionImage.setImageBitmap(image);
            questionImage.setVisibility(View.VISIBLE);
        } else {
            questionImage.setVisibility(View.GONE);
        }

        suppress = true;
        options.removeAllViews();
        int selected = engine.selectedAnswer();
        String[] values = {current.question.option_a, current.question.option_b,
                current.question.option_c, current.question.option_d, current.question.option_e};
        for (int i = 0; i < values.length; i++) {
            if (values[i] == null || values[i].trim().isEmpty()) continue;
            RadioButton rb = new RadioButton(this);
            rb.setId(100 + i);
            rb.setTag(i);
            rb.setText(((char) ('A' + i)) + ". " + values[i]);
            rb.setChecked(selected == i);
            options.addView(rb);
        }
        suppress = false;
        updateTimer();
    }

    private void updateTimer() {
        if (engine == null) return;
        long remaining = engine.remainingMs() / 1000L;
        long minutes = remaining / 60;
        long seconds = remaining % 60;
        timer.setText(String.format("Time left: %02d:%02d", minutes, seconds));
    }

    private void questionList() {
        final int total = engine.questions().size();
        String[] labels = new String[total];
        for (int i = 0; i < total; i++) {
            labels[i] = (i + 1) + (engine.isAnswered(i) ? "  (answered)" : "");
        }
        new AlertDialog.Builder(this)
                .setTitle("Questions")
                .setItems(labels, new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        engine.goTo(which);
                        load();
                    }
                })
                .show();
    }

    private void confirmSubmit() {
        int answered = 0;
        for (int i = 0; i < engine.questions().size(); i++) if (engine.isAnswered(i)) answered++;
        int total = engine.questions().size();
        new AlertDialog.Builder(this)
                .setTitle("Submit exam?")
                .setMessage(answered + " of " + total + " questions answered. Unanswered: " + (total - answered) + ".")
                .setPositiveButton("Submit", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) { submit(false); }
                })
                .setNegativeButton("Cancel", null)
                .show();
    }

    private void submit(boolean timeUp) {
        if (engine == null || engine.isFinished()) return;
        engine.finish();
        ExamResult result = engine.toResult();
        ExamSession.setResult(result);
        ExamSession.setQuestions(engine.questions());
        handler.removeCallbacks(tick);
        if (timeUp) Ui.toast(this, "Time is up. Submitting.");
        startActivity(new Intent(this, ResultActivity.class));
        finish();
    }

    @Override
    public void onBackPressed() {
        new AlertDialog.Builder(this)
                .setTitle("Leave exam?")
                .setMessage("Your answers will be lost.")
                .setPositiveButton("Leave", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) { finish(); }
                })
                .setNegativeButton("Stay", null)
                .show();
    }

    @Override
    protected void onDestroy() {
        handler.removeCallbacks(tick);
        super.onDestroy();
    }
}
