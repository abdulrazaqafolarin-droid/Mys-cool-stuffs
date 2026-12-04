package com.myschool.reusable.ui;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.NotificationHelper;
import com.myschool.reusable.feature.NewsRepository;
import com.myschool.reusable.model.EventItem;
import com.myschool.reusable.model.NewsItem;

import java.util.List;

/** News feed and events list; tapping opens the in-app web viewer. */
public class NewsActivity extends Activity {

    private NewsRepository repo;
    private LinearLayout root;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        NotificationHelper.requestPermission(this);
        repo = new NewsRepository(this);
        root = Ui.column(this);
        Ui.add(root, Ui.title(this, "News & events"));
        progress = Ui.spinner(this);
        Ui.add(root, progress);
        Ui.add(root, Ui.button(this, "Notify latest news", new View.OnClickListener() {
            @Override public void onClick(View v) {
                List<NewsItem> news = repo.cachedNews();
                if (news.isEmpty()) {
                    Ui.toast(NewsActivity.this, "No news loaded yet.");
                } else {
                    repo.notifyNews(news.get(0));
                    Ui.toast(NewsActivity.this, "Notification posted.");
                }
            }
        }));
        Ui.add(root, Ui.button(this, "Refresh", new View.OnClickListener() {
            @Override public void onClick(View v) { load(); }
        }));
        setContentView(Ui.scroll(this, root));
        load();
    }

    private void load() {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<Void>() {
            @Override public Void call() {
                repo.fetchNews(25);
                repo.fetchEvents(25);
                return null;
            }
        }, new ApiClient.Callback<Void>() {
            @Override public void onSuccess(Void value) {
                progress.setVisibility(View.GONE);
                render();
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                render();
                Ui.toast(NewsActivity.this, "Showing cached content.");
            }
        });
    }

    private void render() {
        // Keep the first four children (title, progress, notify, refresh).
        while (root.getChildCount() > 4) root.removeViewAt(4);

        Ui.add(root, Ui.body(this, "Latest news"));
        List<NewsItem> news = repo.cachedNews();
        if (news.isEmpty()) Ui.add(root, Ui.body(this, "No news available."));
        for (final NewsItem item : news) {
            TextView row = Ui.body(this, item.title + "\n" + item.datePosted);
            row.setPadding(0, Ui.dp(this, 10), 0, Ui.dp(this, 10));
            row.setOnClickListener(new View.OnClickListener() {
                @Override public void onClick(View v) { repo.openNews(NewsActivity.this, item); }
            });
            Ui.add(root, row);
        }

        Ui.add(root, Ui.body(this, "Upcoming events"));
        List<EventItem> events = repo.cachedEvents();
        if (events.isEmpty()) Ui.add(root, Ui.body(this, "No events available."));
        for (final EventItem item : events) {
            TextView row = Ui.body(this, item.title + "\n" + item.eventDate);
            row.setPadding(0, Ui.dp(this, 10), 0, Ui.dp(this, 10));
            row.setOnClickListener(new View.OnClickListener() {
                @Override public void onClick(View v) { repo.openEvent(NewsActivity.this, item); }
            });
            Ui.add(root, row);
        }
    }
}
