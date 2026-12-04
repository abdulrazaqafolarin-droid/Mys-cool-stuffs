package com.myschool.reusable.feature;

import android.content.Context;

import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.db.AppDatabase;
import com.myschool.reusable.model.Subject;

import java.util.List;

/** Syllabus list + web URL (SyllabusActivity / SyllabusFragment). */
public class SyllabusRepository {

    private final AppDatabase database;

    public SyllabusRepository(Context context) {
        this.database = AppDatabase.get(context);
    }

    public List<Subject> subjects() {
        return database.subjects().all();
    }

    /** JAMB by default; pass "waec" to use the WAEC syllabus path. */
    public String url(Subject subject, String examBody) {
        if (subject == null) return AppConfig.BASE_URL;
        String base = "waec".equalsIgnoreCase(examBody)
                ? AppConfig.SYLLABUS_WAEC
                : AppConfig.SYLLABUS_JAMB;
        return base + subject.slug;
    }
}
