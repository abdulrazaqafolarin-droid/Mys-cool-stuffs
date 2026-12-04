package com.myschool.reusable.feature;

import android.content.Context;
import android.content.Intent;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.NotificationHelper;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.model.InboxMessage;

import org.json.JSONObject;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Notification features recovered from the APK:
 *  1. unread private-message count (nav_inbox badge)
 *  2. FAQ answer notification toggle
 *  3. local message/news notifications (added; the APK has no push service).
 */
public class NotificationRepository {

    private final Context context;

    public NotificationRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    /** data.count from /api/members/pm/notification_count/. */
    public int unreadCount() {
        if (!SessionManager.get().isLoggedIn()) return 0;
        Map<String, String> p = new LinkedHashMap<>();
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        ApiResponse r = ApiClient.get(AppConfig.PM_NOTIFICATION_COUNT, p);
        if (!r.ok) return 0;
        JSONObject data = r.dataObject();
        if (data == null) return 0;
        return data.optInt("count", data.optInt("unread", 0));
    }

    /** Flips the FAQ e-mail notification flag. */
    public ApiResponse setFaqNotification(int questionId, boolean enabled) {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("question_id", String.valueOf(questionId));
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        p.put("send_notification", enabled ? "1" : "0");
        return ApiClient.get(AppConfig.FAQ_NOTIFICATION, p);
    }

    /** Shows a system notification for a new inbox message. */
    public void notifyMessage(InboxMessage message, Intent openIntent) {
        String title = message.sender == null || message.sender.isEmpty()
                ? "New message" : "New message from " + message.sender;
        String text = message.subject == null || message.subject.isEmpty()
                ? message.message : message.subject;
        NotificationHelper.show(context, 9000 + message.id,
                NotificationHelper.CHANNEL_MESSAGES, title, text, openIntent,
                android.R.drawable.ic_dialog_email);
    }

    public void clear(int notificationId) {
        NotificationHelper.cancel(context, notificationId);
    }

    public void clearAll() {
        NotificationHelper.cancelAll(context);
    }
}
