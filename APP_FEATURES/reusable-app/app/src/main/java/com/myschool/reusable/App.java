package com.myschool.reusable;

import android.app.Application;

import com.myschool.reusable.core.AppBootstrap;

/** Sample Application: initialise session, database and notification channels. */
public class App extends Application {

    @Override
    public void onCreate() {
        super.onCreate();
        AppBootstrap.init(this);
    }
}
