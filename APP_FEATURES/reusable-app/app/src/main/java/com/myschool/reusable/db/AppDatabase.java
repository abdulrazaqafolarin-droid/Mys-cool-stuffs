package com.myschool.reusable.db;

import android.content.Context;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;

/**
 * Offline question bank. If the host app ships
 * assets/Myschool_question_db_2.db it is copied on first launch (exactly like
 * the APK); otherwise an empty schema with the same tables is created.
 */
public class AppDatabase extends SQLiteOpenHelper {

    public static final String DB_NAME = "myschool_question_db_2.db";
    public static final int DB_VERSION = 2;

    private static AppDatabase instance;

    private AppDatabase(Context context) {
        super(context.getApplicationContext(), DB_NAME, null, DB_VERSION);
    }

    public static synchronized AppDatabase get(Context context) {
        if (instance == null) {
            copyAssetIfNeeded(context.getApplicationContext());
            instance = new AppDatabase(context);
        }
        return instance;
    }

    public QuestionDao questions() {
        return new QuestionDao(getWritableDatabase());
    }

    public SubjectDao subjects() {
        return new SubjectDao(getWritableDatabase());
    }

    private static void copyAssetIfNeeded(Context context) {
        File dbFile = context.getDatabasePath(DB_NAME);
        if (dbFile.exists() && dbFile.length() > 0) return;
        File parent = dbFile.getParentFile();
        if (parent != null) parent.mkdirs();
        InputStream in = null;
        OutputStream out = null;
        try {
            in = context.getAssets().open(DB_NAME);
            out = new FileOutputStream(dbFile);
            byte[] buffer = new byte[8192];
            int n;
            while ((n = in.read(buffer)) != -1) out.write(buffer, 0, n);
            out.flush();
        } catch (Exception ignored) {
            // No bundled database: onCreate() will create the empty schema.
        } finally {
            try { if (in != null) in.close(); } catch (Exception ignored) {}
            try { if (out != null) out.close(); } catch (Exception ignored) {}
        }
    }

    @Override
    public void onCreate(SQLiteDatabase db) {
        db.execSQL("CREATE TABLE IF NOT EXISTS questions (" +
                "_id INTEGER PRIMARY KEY NOT NULL, cat_id INTEGER, ref_id INTEGER DEFAULT NULL, " +
                "exam_body VARCHAR, exam_year VARCHAR, question TEXT NOT NULL, " +
                "option_a TEXT, option_b TEXT, option_c TEXT, option_d TEXT, option_e TEXT, " +
                "correct_answer VARCHAR, explanation TEXT, photo VARCHAR, answer_photo VARCHAR, " +
                "date_added INTEGER, date_updated INTEGER)");
        db.execSQL("CREATE TABLE IF NOT EXISTS question_categories (" +
                "_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, title VARCHAR NOT NULL, " +
                "short_title VARCHAR NOT NULL, description TEXT, slug VARCHAR NOT NULL UNIQUE)");
        db.execSQL("CREATE TABLE IF NOT EXISTS question_ref (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, content TEXT NOT NULL, update_date INTEGER NOT NULL)");
        db.execSQL("CREATE TABLE IF NOT EXISTS faculty_info (" +
                "_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, title VARCHAR NOT NULL UNIQUE, " +
                "slug VARCHAR NOT NULL UNIQUE, code VARCHAR NOT NULL UNIQUE)");
        db.execSQL("CREATE TABLE IF NOT EXISTS course_info (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, title VARCHAR NOT NULL, " +
                "faculty_id INTEGER NOT NULL, slug VARCHAR NOT NULL UNIQUE)");
        db.execSQL("CREATE TABLE IF NOT EXISTS comm_info (" +
                "id INTEGER PRIMARY KEY NOT NULL, acronym VARCHAR NOT NULL, title VARCHAR NOT NULL, category VARCHAR)");
        db.execSQL("CREATE INDEX IF NOT EXISTS idx_questions_cat ON questions(cat_id)");
        db.execSQL("CREATE INDEX IF NOT EXISTS idx_questions_body ON questions(exam_body)");
        db.execSQL("CREATE INDEX IF NOT EXISTS idx_questions_year ON questions(exam_year)");
    }

    @Override
    public void onUpgrade(SQLiteDatabase db, int oldVersion, int newVersion) {
        // The bundled DB already contains the tables. Create anything missing
        // rather than deleting a 45k-question bank.
        onCreate(db);
    }
}
