package com.myschool.reusable.feature;

import android.app.Activity;
import android.content.Intent;

import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.WebViewActivity;

import java.util.ArrayList;
import java.util.List;

/** Services / agent links from UtilityHelper.getServices(). */
public class ServicesRepository {

    public static class ServiceItem {
        public final String title;
        public final String url;

        public ServiceItem(String title, String url) {
            this.title = title;
            this.url = url;
        }

        @Override public String toString() { return title; }
    }

    public List<ServiceItem> services() {
        List<ServiceItem> out = new ArrayList<>();
        for (String[] row : AppConfig.SERVICES) {
            if (row != null && row.length >= 2) out.add(new ServiceItem(row[0], row[1]));
        }
        return out;
    }

    /** Opens the service page in the shared web viewer. */
    public void open(Activity activity, ServiceItem item) {
        if (item == null) return;
        Intent i = new Intent(activity, WebViewActivity.class);
        i.putExtra(WebViewActivity.EXTRA_URL, item.url);
        i.putExtra(WebViewActivity.EXTRA_TITLE, item.title);
        activity.startActivity(i);
    }
}
