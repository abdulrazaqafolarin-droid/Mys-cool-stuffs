package com.myschool.reusable.feature;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;

import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.model.CustomSettings;

import java.util.List;

/** Contact screen: phone dialer and e-mail chooser (ContactActivity). */
public class ContactRepository {

    private final Context context;

    public ContactRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public CustomSettings settings() {
        return SessionManager.get().getCustomSettings();
    }

    public List<String> phones() {
        return settings().phones;
    }

    public List<String> emails() {
        return settings().emails;
    }

    public String website() {
        return settings().website;
    }

    /** ACTION_DIAL does not need CALL_PHONE permission. */
    public void dial(Activity activity, String phone) {
        if (phone == null || phone.trim().isEmpty()) return;
        Intent i = new Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + phone.trim()));
        activity.startActivity(i);
    }

    /** Same extras as ContactActivity.sendMail(). */
    public void sendEmail(Activity activity, String email) {
        if (email == null || email.trim().isEmpty()) return;
        Intent i = new Intent(Intent.ACTION_SEND);
        i.setType("plain/text");
        i.putExtra(Intent.EXTRA_EMAIL, new String[]{email.trim()});
        i.putExtra(Intent.EXTRA_SUBJECT, "Complain on MYSCHOOL Mobile App");
        i.putExtra(Intent.EXTRA_TEXT, "");
        activity.startActivity(Intent.createChooser(i, "Send mail..."));
    }

    public void openWebsite(Activity activity) {
        String url = website();
        if (url == null || url.isEmpty()) return;
        if (!url.startsWith("http")) url = "http://" + url;
        activity.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
    }
}
