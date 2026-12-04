package com.myschool.reusable.ui;

import android.app.AlertDialog;
import android.content.Context;
import android.graphics.Color;
import android.text.InputType;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.util.List;

/** Small programmatic-UI helpers so the sample screens need no XML resources. */
public final class Ui {

    private Ui() {}

    public static int dp(Context c, int value) {
        return (int) (value * c.getResources().getDisplayMetrics().density + 0.5f);
    }

    public static LinearLayout column(Context c) {
        LinearLayout layout = new LinearLayout(c);
        layout.setOrientation(LinearLayout.VERTICAL);
        int p = dp(c, 16);
        layout.setPadding(p, p, p, p);
        layout.setBackgroundColor(Color.WHITE);
        return layout;
    }

    public static ScrollView scroll(Context c, View content) {
        ScrollView scroll = new ScrollView(c);
        scroll.addView(content, new ScrollView.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        return scroll;
    }

    public static TextView title(Context c, String text) {
        TextView v = new TextView(c);
        v.setText(text);
        v.setTextSize(22);
        v.setTextColor(Color.rgb(20, 40, 80));
        v.setPadding(0, 0, 0, dp(c, 12));
        return v;
    }

    public static TextView body(Context c, String text) {
        TextView v = new TextView(c);
        v.setText(text);
        v.setTextSize(15);
        v.setTextColor(Color.rgb(40, 40, 40));
        v.setPadding(0, dp(c, 4), 0, dp(c, 8));
        return v;
    }

    public static EditText input(Context c, String hint, int inputType) {
        EditText e = new EditText(c);
        e.setHint(hint);
        e.setInputType(inputType);
        e.setSingleLine(true);
        return e;
    }

    public static EditText password(Context c, String hint) {
        return input(c, hint, InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
    }

    public static Button button(Context c, String text, View.OnClickListener listener) {
        Button b = new Button(c);
        b.setText(text);
        b.setAllCaps(false);
        b.setOnClickListener(listener);
        return b;
    }

    public static ProgressBar spinner(Context c) {
        ProgressBar p = new ProgressBar(c);
        p.setVisibility(View.GONE);
        return p;
    }

    public static ListView list(Context c, List<String> items,
                                android.widget.AdapterView.OnItemClickListener listener) {
        ListView list = new ListView(c);
        list.setAdapter(new ArrayAdapter<>(c, android.R.layout.simple_list_item_1, items));
        list.setOnItemClickListener(listener);
        return list;
    }

    public static void toast(Context c, String message) {
        Toast.makeText(c, message == null ? "" : message, Toast.LENGTH_LONG).show();
    }

    public static void alert(Context c, String title, String message) {
        new AlertDialog.Builder(c).setTitle(title).setMessage(message)
                .setPositiveButton("OK", null).show();
    }

    public static void add(LinearLayout parent, View child) {
        parent.addView(child, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
    }
}
