package com.myschool.reusable.core;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * Parsed server envelope: { "status": 1, "message": "...", "data": ... }
 *
 * The original app sometimes reads status as a String and sometimes as an int,
 * so both are accepted here.
 */
public final class ApiResponse {

    public final boolean ok;
    public final int status;
    public final String message;
    public final JSONObject json;
    public final String raw;

    private ApiResponse(boolean ok, int status, String message, JSONObject json, String raw) {
        this.ok = ok;
        this.status = status;
        this.message = message;
        this.json = json;
        this.raw = raw;
    }

    public static ApiResponse parse(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return failure("No internet connection.");
        }
        try {
            JSONObject o = new JSONObject(raw);
            int status = asInt(o.opt("status"));
            String message = o.optString("message", "");
            return new ApiResponse(status == 1, status, message, o, raw);
        } catch (JSONException e) {
            return failure("Could not parse API output.");
        }
    }

    public static ApiResponse fromObject(JSONObject o) {
        if (o == null) return failure("Could not parse API output.");
        int status = asInt(o.opt("status"));
        return new ApiResponse(status == 1, status, o.optString("message", ""), o, o.toString());
    }

    public static ApiResponse failure(String message) {
        return new ApiResponse(false, 0, message, null, null);
    }

    public static ApiResponse success(JSONObject data) {
        try {
            JSONObject o = new JSONObject();
            o.put("status", 1);
            o.put("data", data == null ? JSONObject.NULL : data);
            return new ApiResponse(true, 1, "", o, o.toString());
        } catch (JSONException e) {
            return failure(e.getMessage());
        }
    }

    public JSONObject dataObject() {
        if (json == null) return null;
        JSONObject d = json.optJSONObject(AppConfig.KEY_DATA);
        return d;
    }

    public JSONArray dataArray() {
        if (json == null) return null;
        return json.optJSONArray(AppConfig.KEY_DATA);
    }

    public JSONObject dataAsObjectOrSelf() {
        JSONObject d = dataObject();
        return d != null ? d : json;
    }

    private static int asInt(Object v) {
        if (v instanceof Number) return ((Number) v).intValue();
        if (v instanceof Boolean) return ((Boolean) v) ? 1 : 0;
        if (v == null || v == JSONObject.NULL) return 0;
        String s = String.valueOf(v).trim();
        if ("true".equalsIgnoreCase(s)) return 1;
        if ("false".equalsIgnoreCase(s)) return 0;
        try {
            return (int) Double.parseDouble(s);
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    @Override
    public String toString() {
        return "ApiResponse{ok=" + ok + ", status=" + status + ", message='" + message + "'}";
    }
}
