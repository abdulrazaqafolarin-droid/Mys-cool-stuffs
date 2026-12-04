package com.myschool.reusable.core;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Handler;
import android.os.Looper;

import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Small dependency-free HTTP client that reproduces the behaviour of the
 * original APIRequestHandler (GET with query parameters, optional form POST,
 * bitmap download, asynchronous wrapper).
 *
 * Never call the synchronous methods on the Android main thread.
 */
public final class ApiClient {

    private ApiClient() {}

    public static final int TIMEOUT_MS = 30_000;

    private static final ExecutorService IO = Executors.newFixedThreadPool(3);
    private static final Handler MAIN = new Handler(Looper.getMainLooper());

    public interface Callback<T> {
        void onSuccess(T value);
        void onError(Exception error);
    }

    /** Runs work on a background thread and delivers the result on the main thread. */
    public static <T> void runAsync(final Callable<T> work, final Callback<T> callback) {
        IO.execute(new Runnable() {
            @Override public void run() {
                try {
                    final T value = work.call();
                    if (callback != null) {
                        MAIN.post(new Runnable() {
                            @Override public void run() { callback.onSuccess(value); }
                        });
                    }
                } catch (final Exception e) {
                    if (callback != null) {
                        MAIN.post(new Runnable() {
                            @Override public void run() { callback.onError(e); }
                        });
                    }
                }
            }
        });
    }

    // ------------------------------------------------------------------ GET

    public static ApiResponse get(String url, Map<String, ?> params) {
        try {
            return ApiResponse.parse(getRaw(url, params));
        } catch (IOException e) {
            return ApiResponse.failure("No internet connection.");
        }
    }

    /** Returns the raw body. Useful for the /count endpoints which return an integer. */
    public static String getRaw(String url, Map<String, ?> params) throws IOException {
        HttpURLConnection con = null;
        try {
            con = (HttpURLConnection) new URL(urlWithParams(url, params)).openConnection();
            con.setRequestMethod("GET");
            con.setRequestProperty("User-Agent", "Mozilla/5.0 (Android; MySchool Reusable)");
            con.setConnectTimeout(TIMEOUT_MS);
            con.setReadTimeout(TIMEOUT_MS);
            int code = con.getResponseCode();
            InputStream in = code >= 200 && code < 300 ? con.getInputStream() : con.getErrorStream();
            String body = readFully(in);
            if (code < 200 || code >= 300) {
                throw new IOException("HTTP " + code + ": " + body);
            }
            return body;
        } finally {
            if (con != null) con.disconnect();
        }
    }

    // ----------------------------------------------------------------- POST

    public static ApiResponse post(String url, Map<String, ?> params) {
        HttpURLConnection con = null;
        try {
            con = (HttpURLConnection) new URL(url).openConnection();
            con.setRequestMethod("POST");
            con.setDoOutput(true);
            con.setConnectTimeout(TIMEOUT_MS);
            con.setReadTimeout(TIMEOUT_MS);
            con.setRequestProperty("Content-Type", "application/x-www-form-urlencoded; charset=UTF-8");
            con.setRequestProperty("User-Agent", "Mozilla/5.0 (Android; MySchool Reusable)");

            byte[] payload = encode(withoutDeviceType(params)).getBytes(StandardCharsets.UTF_8);
            con.setFixedLengthStreamingMode(payload.length);
            OutputStream out = con.getOutputStream();
            out.write(payload);
            out.flush();
            out.close();

            int code = con.getResponseCode();
            InputStream in = code >= 200 && code < 300 ? con.getInputStream() : con.getErrorStream();
            String body = readFully(in);
            if (code < 200 || code >= 300) return ApiResponse.failure("HTTP " + code);
            return ApiResponse.parse(body);
        } catch (IOException e) {
            return ApiResponse.failure("No internet connection.");
        } finally {
            if (con != null) con.disconnect();
        }
    }

    // --------------------------------------------------------------- bitmap

    public static Bitmap getBitmap(String imageUrl) {
        HttpURLConnection con = null;
        try {
            con = (HttpURLConnection) new URL(imageUrl).openConnection();
            con.setConnectTimeout(TIMEOUT_MS);
            con.setReadTimeout(TIMEOUT_MS);
            if (con.getResponseCode() != 200) return null;
            InputStream in = con.getInputStream();
            try {
                return BitmapFactory.decodeStream(in);
            } finally {
                in.close();
            }
        } catch (Exception e) {
            return null;
        } finally {
            if (con != null) con.disconnect();
        }
    }

    // ---------------------------------------------------------------- utils

    /**
     * Appends parameters to a URL, always adding device_type=mobile like the
     * original makeGetRequest().
     */
    public static String urlWithParams(String url, Map<String, ?> params) {
        Map<String, Object> p = new LinkedHashMap<>();
        if (params != null) p.putAll(params);
        if (!p.containsKey("device_type")) p.put("device_type", AppConfig.DEVICE_TYPE);
        String query = encode(p);
        if (query.isEmpty()) return url;
        return url + (url.contains("?") ? "&" : "?") + query;
    }

    /** URL-encodes key/value pairs. Values are converted with String.valueOf. */
    public static String encode(Map<String, ?> params) {
        if (params == null || params.isEmpty()) return "";
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, ?> e : params.entrySet()) {
            if (sb.length() > 0) sb.append('&');
            sb.append(enc(e.getKey())).append('=').append(enc(e.getValue()));
        }
        return sb.toString();
    }

    private static Map<String, ?> withoutDeviceType(Map<String, ?> params) {
        if (params == null) return new LinkedHashMap<String, Object>();
        Map<String, Object> copy = new LinkedHashMap<>();
        for (Map.Entry<String, ?> e : params.entrySet()) {
            if (!"device_type".equals(e.getKey())) copy.put(e.getKey(), e.getValue());
        }
        return copy;
    }

    private static String enc(Object value) {
        try {
            return URLEncoder.encode(value == null ? "" : String.valueOf(value), "UTF-8");
        } catch (Exception e) {
            return "";
        }
    }

    private static String readFully(InputStream in) throws IOException {
        if (in == null) return "";
        BufferedReader reader = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8));
        StringBuilder sb = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) sb.append(line);
        reader.close();
        return sb.toString();
    }

    /** Convenience for callers that only need a byte array. */
    public static byte[] readBytes(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buffer = new byte[8192];
        int n;
        while ((n = in.read(buffer)) != -1) out.write(buffer, 0, n);
        return out.toByteArray();
    }
}
