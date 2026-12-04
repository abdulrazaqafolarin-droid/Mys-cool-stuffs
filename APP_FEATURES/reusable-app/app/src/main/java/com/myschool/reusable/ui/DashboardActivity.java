package com.myschool.reusable.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.NotificationHelper;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.feature.NotificationRepository;

/** Navigation shell / dashboard (BaseActivity + HomeActivity + DashboardActivity). */
public class DashboardActivity extends Activity {

    private TextView badge;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        SessionManager.init(getApplicationContext());
        NotificationHelper.requestPermission(this);
        if (!SessionManager.get().isLoggedIn()) {
            startActivity(new Intent(this, LoginActivity.class));
            finish();
            return;
        }

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, SessionManager.get().getCustomSettings().app_name));
        Ui.add(root, Ui.body(this, "Welcome, " + SessionManager.get().getUser().fullName()
                + (SessionManager.get().isAccountActivated() ? " (activated)" : " (not activated)")));

        badge = Ui.body(this, "");
        Ui.add(root, badge);
        refreshBadge();

        Ui.add(root, Ui.button(this, "Take exam", go(ExamSetupActivity.class)));
        Ui.add(root, Ui.button(this, "Custom exam", go(CustomExamActivity.class)));
        Ui.add(root, Ui.button(this, "Study past questions", go(StudyActivity.class)));
        Ui.add(root, Ui.button(this, "News & events", go(NewsActivity.class)));
        Ui.add(root, Ui.button(this, "Inbox", go(InboxActivity.class)));
        Ui.add(root, Ui.button(this, "Exam ranking", go(RankingActivity.class)));
        Ui.add(root, Ui.button(this, "Syllabus", go(SyllabusActivity.class)));
        Ui.add(root, Ui.button(this, "FAQ / Q&A", go(FaqActivity.class)));
        Ui.add(root, Ui.button(this, "Brochure", go(BrochureActivity.class)));
        Ui.add(root, Ui.button(this, "Activation & payment", go(PaymentActivity.class)));
        Ui.add(root, Ui.button(this, "Services", go(ServicesActivity.class)));
        Ui.add(root, Ui.button(this, "Contact", go(ContactActivity.class)));
        Ui.add(root, Ui.button(this, "Settings & sync", go(SettingsActivity.class)));
        Ui.add(root, Ui.button(this, "Profile", go(ProfileActivity.class)));
        Ui.add(root, Ui.button(this, "Calculator", go(CalculatorActivity.class)));
        Ui.add(root, Ui.button(this, "Logout", new View.OnClickListener() {
            @Override public void onClick(View v) {
                SessionManager.get().logout();
                startActivity(new Intent(DashboardActivity.this, LoginActivity.class));
                finish();
            }
        }));

        setContentView(Ui.scroll(this, root));
    }

    private View.OnClickListener go(final Class<?> target) {
        return new View.OnClickListener() {
            @Override public void onClick(View v) {
                startActivity(new Intent(DashboardActivity.this, target));
            }
        };
    }

    private void refreshBadge() {
        ApiClient.runAsync(new java.util.concurrent.Callable<Integer>() {
            @Override public Integer call() {
                return new NotificationRepository(DashboardActivity.this).unreadCount();
            }
        }, new ApiClient.Callback<Integer>() {
            @Override public void onSuccess(Integer count) {
                badge.setText(count == null || count == 0 ? "No unread messages"
                        : count + " unread message" + (count == 1 ? "" : "s"));
            }
            @Override public void onError(Exception e) { }
        });
    }
}
