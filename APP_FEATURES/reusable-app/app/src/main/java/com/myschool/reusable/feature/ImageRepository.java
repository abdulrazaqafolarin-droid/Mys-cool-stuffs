package com.myschool.reusable.feature;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.model.Question;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;

/**
 * Question images. The APK ships them as assets under
 * exam_images/question/<name>.png; the same filename rule is reproduced here,
 * and remote images can also be downloaded and cached.
 */
public class ImageRepository {

    public static final String QUESTION_FOLDER = "exam_images/question/";
    public static final String ANSWER_FOLDER = "exam_images/answer/";
    public static final String CACHE_DIR = "myschool_images";

    private final Context context;

    public ImageRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    /** GetNewFileName(): strip the extension and force .png. */
    public static String filenameFor(String photo) {
        if (photo == null) return "";
        int dot = photo.lastIndexOf('.');
        return dot < 0 ? "" : photo.substring(0, dot) + ".png";
    }

    public Bitmap questionImage(Question question) {
        if (question == null || question.photo == null || question.photo.isEmpty()) return null;
        return asset(QUESTION_FOLDER + filenameFor(question.photo));
    }

    public Bitmap answerImage(Question question) {
        if (question == null || question.answer_photo == null || question.answer_photo.isEmpty()) return null;
        return asset(ANSWER_FOLDER + filenameFor(question.answer_photo));
    }

    public Bitmap asset(String path) {
        InputStream in = null;
        try {
            in = context.getAssets().open(path);
            return BitmapFactory.decodeStream(in);
        } catch (Exception e) {
            return null;
        } finally {
            try { if (in != null) in.close(); } catch (Exception ignored) {}
        }
    }

    public Bitmap download(String url) {
        return ApiClient.getBitmap(url);
    }

    /** Saves to app-private storage (UtilityHelper.saveImage). */
    public boolean save(Bitmap bitmap, String directory, String fileName) {
        if (bitmap == null) return false;
        FileOutputStream out = null;
        try {
            File dir = context.getDir(directory, Context.MODE_PRIVATE);
            File file = new File(dir, fileName);
            out = new FileOutputStream(file);
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out);
            return true;
        } catch (Exception e) {
            return false;
        } finally {
            try { if (out != null) out.close(); } catch (Exception ignored) {}
        }
    }

    /** Loads from app-private storage (UtilityHelper.loadImage). */
    public Bitmap load(String directory, String fileName) {
        FileInputStream in = null;
        try {
            File dir = context.getDir(directory, Context.MODE_PRIVATE);
            in = new FileInputStream(new File(dir, fileName));
            return BitmapFactory.decodeStream(in);
        } catch (Exception e) {
            return null;
        } finally {
            try { if (in != null) in.close(); } catch (Exception ignored) {}
        }
    }

    public Bitmap loadCached(String fileName) {
        return load(CACHE_DIR, fileName);
    }

    public boolean saveCached(Bitmap bitmap, String fileName) {
        return save(bitmap, CACHE_DIR, fileName);
    }

    public void clearCache() {
        File dir = context.getDir(CACHE_DIR, Context.MODE_PRIVATE);
        File[] files = dir.listFiles();
        if (files == null) return;
        for (File f : files) f.delete();
    }
}
