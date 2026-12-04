package com.myschool.reusable.feature;

import android.content.Context;
import android.content.SharedPreferences;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.AppConfig;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.model.OrderInfo;

import org.json.JSONObject;

import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Map;

/** Order info, payment configuration and hosted-checkout URL. */
public class PaymentRepository {

    public static final String PAYSTACK = "paystack";
    public static final String VOGUEPAY = "voguepay";
    public static final String CASHENVOY = "cashenvoy";

    private final Context context;

    public PaymentRepository(Context context) {
        this.context = context.getApplicationContext();
    }

    public static class PaymentConfig {
        public String paymentUrl = "";
        public final Map<String, String> config = new LinkedHashMap<>();
        public boolean ok;

        public String checkoutUrl() {
            String query = ApiClient.encode(config);
            return query.isEmpty() ? paymentUrl : paymentUrl + (paymentUrl.contains("?") ? "&" : "?") + query;
        }
    }

    public OrderInfo orderInfo() {
        Map<String, String> p = new LinkedHashMap<>();
        p.put("tag", "order_info");
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));
        p.put("source", AppConfig.SOURCE);
        ApiResponse r = ApiClient.get(AppConfig.ORDER_INFO, p);
        if (!r.ok) return null;
        OrderInfo info = OrderInfo.fromJson(r.dataObject());
        saveOrder(info);
        return info;
    }

    public PaymentConfig paymentConfig(String payType) {
        PaymentConfig out = new PaymentConfig();
        SharedPreferences prefs = context.getSharedPreferences(AppConfig.PREF_ORDER, Context.MODE_PRIVATE);
        int orderId = prefs.getInt(AppConfig.PREF_ORDER_ID, 0);
        if (orderId == 0) {
            OrderInfo info = orderInfo();
            if (info != null) orderId = info.orderId;
        }
        Map<String, String> p = new LinkedHashMap<>();
        p.put("order_id", String.valueOf(orderId));
        p.put("pay_type", payType);
        p.put("user_id", String.valueOf(SessionManager.get().getUserId()));

        ApiResponse r = ApiClient.get(AppConfig.PAYMENT_CONFIG, p);
        if (!r.ok) return out;
        JSONObject data = r.dataObject();
        if (data == null) return out;
        out.paymentUrl = data.optString("payment_url", data.optString("url", ""));
        JSONObject cfg = data.optJSONObject("config");
        if (cfg != null) {
            Iterator<String> keys = cfg.keys();
            while (keys.hasNext()) {
                String k = keys.next();
                out.config.put(k, cfg.optString(k));
            }
        }
        out.ok = !out.paymentUrl.isEmpty();
        return out;
    }

    public void saveOrder(OrderInfo info) {
        if (info == null) return;
        SharedPreferences.Editor e = context
                .getSharedPreferences(AppConfig.PREF_ORDER, Context.MODE_PRIVATE).edit();
        if (info.orderId != 0) e.putInt(AppConfig.PREF_ORDER_ID, info.orderId);
        if (!info.orderCode.isEmpty()) e.putString(AppConfig.PREF_ORDER_CODE, info.orderCode);
        if (!info.activationAmount.isEmpty()) {
            e.putString(AppConfig.PREF_ACTIVATION_AMOUNT, info.activationAmount);
        }
        e.apply();
    }

    public String orderCode() {
        return context.getSharedPreferences(AppConfig.PREF_ORDER, Context.MODE_PRIVATE)
                .getString(AppConfig.PREF_ORDER_CODE, "");
    }

    public String activationAmount() {
        return context.getSharedPreferences(AppConfig.PREF_ORDER, Context.MODE_PRIVATE)
                .getString(AppConfig.PREF_ACTIVATION_AMOUNT, "");
    }
}
