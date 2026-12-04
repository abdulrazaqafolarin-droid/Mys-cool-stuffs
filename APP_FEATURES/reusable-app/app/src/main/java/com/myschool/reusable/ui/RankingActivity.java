package com.myschool.reusable.ui;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.feature.RankingRepository;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/** Daily / weekly / challenge ranking with paging. */
public class RankingActivity extends Activity {

    private final List<JSONObject> rows = new ArrayList<>();
    private RankingRepository repo;
    private LinearLayout list;
    private ProgressBar progress;
    private TextView header;
    private String viewOption = RankingRepository.DAILY;
    private int offset;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new RankingRepository(this);

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Exam ranking"));
        header = Ui.body(this, "");
        Ui.add(root, header);

        RadioGroup group = new RadioGroup(this);
        group.setOrientation(RadioGroup.HORIZONTAL);
        RadioButton daily = new RadioButton(this); daily.setText("Daily"); daily.setId(1);
        RadioButton weekly = new RadioButton(this); weekly.setText("Weekly"); weekly.setId(2);
        RadioButton challenge = new RadioButton(this); challenge.setText("Challenge"); challenge.setId(3);
        group.addView(daily); group.addView(weekly); group.addView(challenge);
        group.check(1);
        group.setOnCheckedChangeListener(new RadioGroup.OnCheckedChangeListener() {
            @Override public void onCheckedChanged(RadioGroup g, int id) {
                viewOption = id == 2 ? RankingRepository.WEEKLY
                        : id == 3 ? RankingRepository.CHALLENGE : RankingRepository.DAILY;
                offset = 0;
                rows.clear();
                RankingRepository.clearCache();
                load();
            }
        });
        Ui.add(root, group);

        progress = Ui.spinner(this);
        Ui.add(root, progress);
        list = new LinearLayout(this);
        list.setOrientation(LinearLayout.VERTICAL);
        Ui.add(root, list);
        Ui.add(root, Ui.button(this, "Load more", new View.OnClickListener() {
            @Override public void onClick(View v) { load(); }
        }));

        setContentView(Ui.scroll(this, root));
        load();
    }

    private void load() {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<RankingRepository.RankingPage>() {
            @Override public RankingRepository.RankingPage call() {
                return repo.fetch(viewOption, 50, offset);
            }
        }, new ApiClient.Callback<RankingRepository.RankingPage>() {
            @Override public void onSuccess(RankingRepository.RankingPage page) {
                progress.setVisibility(View.GONE);
                if (page == null) return;
                if (page.user != null) {
                    String points = text(page.user, "points", "score", "total_score", "jamb_score");
                    String count = text(page.user, "exam_count", "exams", "attempts");
                    if (!count.isEmpty()) {
                        header.setText("You: " + text(page.user, "display_name", "name", "username")
                                + " — Points: " + points + " from " + count + " CBT");
                    } else {
                        header.setText("You: " + text(page.user, "display_name", "name", "username")
                                + " — Points: " + points);
                    }
                }
                rows.addAll(page.rows);
                offset += page.rows.size();
                render();
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(RankingActivity.this, e.getMessage());
            }
        });
    }

    private void render() {
        list.removeAllViews();
        for (int i = 0; i < rows.size(); i++) {
            JSONObject o = rows.get(i);
            String name = text(o, "username", "display_name", "name");
            String points = text(o, "points", "score", "total_score");
            String count = text(o, "exam_count", "exams", "attempts");
            String jamb = text(o, "jamb_score");
            String timeAdv = text(o, "time_adv");
            String line = (i + 1) + ". " + name + "  -  " + points + " points"
                    + (count.isEmpty() ? "" : " (" + count + " CBT)")
                    + (jamb.isEmpty() ? "" : "\nJAMB: " + jamb)
                    + (timeAdv.isEmpty() ? "" : "   Time adv: " + timeAdv);
            list.addView(Ui.body(this, line));
        }
        if (rows.isEmpty()) list.addView(Ui.body(this, "No ranking entries."));
    }

    private static String text(JSONObject o, String... keys) {
        for (String k : keys) {
            String v = o.optString(k, "");
            if (!v.isEmpty()) return v;
        }
        return "";
    }
}
