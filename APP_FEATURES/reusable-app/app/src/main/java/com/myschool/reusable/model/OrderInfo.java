package com.myschool.reusable.model;

import org.json.JSONObject;

/** data returned by /api/app/order_info. */
public class OrderInfo {
    public int orderId;
    public String orderCode = "";
    public String activationAmount = "";
    public String status = "";
    public JSONObject raw;

    public static OrderInfo fromJson(JSONObject o) {
        OrderInfo i = new OrderInfo();
        i.raw = o;
        if (o == null) return i;
        i.orderId = o.optInt("order_id", o.optInt("order_ID", o.optInt("id", 0)));
        i.orderCode = o.optString("order_code", "");
        i.activationAmount = o.optString("activation_amount", o.optString("amount", ""));
        i.status = o.optString("status", "");
        return i;
    }
}
