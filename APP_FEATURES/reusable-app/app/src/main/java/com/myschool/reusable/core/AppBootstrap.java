package com.myschool.reusable.core;

import android.app.Application;

import com.myschool.reusable.db.AppDatabase;

/**
 * Call once from Application.onCreate():
 *
 *   AppBootstrap.init(this);
 */
public final class AppBootstrap {

    private AppBootstrap() {}

    public static void init(Application application) {
        SessionManager.init(application);
        AppDatabase.get(application);          // opens / copies the bundled question bank
        NotificationHelper.ensureChannels(application);
    }
}
