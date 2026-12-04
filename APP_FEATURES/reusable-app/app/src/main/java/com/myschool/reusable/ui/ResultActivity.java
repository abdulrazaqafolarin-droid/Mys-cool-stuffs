package com.myschool.reusable.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.feature.ExamRepository;
import com.myschool.reusable.model.ExamResult;

/** Result summary and server submission (ResultFragment + ExamResultActivity). */
public class ResultActivity extends Activity {

    private ExamResult result;
    private TextView status;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        result = ExamSession.getResult();
        if (result == null) {
            Ui.toast(this, "No result to show.");
            finish();
            return;
        }

        int total = result.total_questions;
        int attempted = result.num_attempted;
        int correct = result.num_correct;
        int wrong = attempted - correct;
        int skipped = total - attempted;
        long jamb = total == 0 ? 0 : Math.round(((double) correct / total) * AppConfig.JAMB_MAX_SCORE);
        int percentage = (int) ((jamb / (double) AppConfig.JAMB_MAX_SCORE) * 100);

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Result"));
        Ui.add(root, Ui.body(this, "Score: " + jamb + " / " + AppConfig.JAMB_MAX_SCORE
                + "  (" + percentage + "%)"));
        Ui.add(root, Ui.body(this, "Correct: " + correct));
        Ui.add(root, Ui.body(this, "Wrong: " + wrong));
        Ui.add(root, Ui.body(this, "Skipped: " + skipped));
        Ui.add(root, Ui.body(this, "Attempted: " + attempted + " of " + total));
        Ui.add(root, Ui.body(this, "Time spent: " + formatTime(result.time_spent)));

        status = Ui.body(this, "");
        Ui.add(root, status);

        Ui.add(root, Ui.button(this, "Review answers", new View.OnClickListener() {
            @Override public void onClick(View v) {
                startActivity(new Intent(ResultActivity.this, ReviewActivity.class));
            }
        }));
        Ui.add(root, Ui.button(this, "Post result to server", new View.OnClickListener() {
            @Override public void onClick(View v) { post(); }
        }));
        Ui.add(root, Ui.button(this, "View ranking", new View.OnClickListener() {
            @Override public void onClick(View v) {
                startActivity(new Intent(ResultActivity.this, RankingActivity.class));
            }
        }));
        Ui.add(root, Ui.button(this, "Dashboard", new View.OnClickListener() {
            @Override public void onClick(View v) {
                startActivity(new Intent(ResultActivity.this, DashboardActivity.class));
                finish();
            }
        }));

        setContentView(Ui.scroll(this, root));
    }

    private void post() {
        status.setText("Posting...");
        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
            @Override public ApiResponse call() {
                return new ExamRepository(ResultActivity.this).postResult(result);
            }
        }, new ApiClient.Callback<ApiResponse>() {
            @Override public void onSuccess(ApiResponse r) {
                status.setText(r.ok ? "Result posted." : "Post failed: " + r.message);
            }
            @Override public void onError(Exception e) {
                status.setText("Post failed: " + e.getMessage());
            }
        });
    }

    private static String formatTime(long seconds) {
        long m = seconds / 60;
        long s = seconds % 60;
        return String.format("%02d:%02d", m, s);
    }
}
