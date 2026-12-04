package com.myschool.reusable.ui;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;

import com.myschool.reusable.feature.CalculatorEngine;

/** Small calculator screen using CalculatorEngine (CalculatorFragment equivalent). */
public class CalculatorActivity extends Activity {

    private EditText display;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Calculator"));
        display = Ui.input(this, "Expression", android.text.InputType.TYPE_CLASS_TEXT);
        Ui.add(root, display);

        String[] keys = {
                "7", "8", "9", "/",
                "4", "5", "6", "*",
                "1", "2", "3", "-",
                "0", ".", "(", ")",
                "+", "sqrt", "C", "="
        };
        for (int i = 0; i < keys.length; i++) {
            if (i % 4 == 0) {
                LinearLayout row = new LinearLayout(this);
                row.setOrientation(LinearLayout.HORIZONTAL);
                root.addView(row, new LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT));
            }
            final String key = keys[i];
            Button button = Ui.button(this, key, new View.OnClickListener() {
                @Override public void onClick(View v) { press(key); }
            });
            ((LinearLayout) root.getChildAt(root.getChildCount() - 1)).addView(
                    button, new LinearLayout.LayoutParams(0,
                            LinearLayout.LayoutParams.WRAP_CONTENT, 1));
        }

        setContentView(Ui.scroll(this, root));
    }

    private void press(String key) {
        String current = display.getText().toString();
        if ("C".equals(key)) {
            display.setText("");
        } else if ("=".equals(key)) {
            display.setText(CalculatorEngine.format(CalculatorEngine.evaluate(current)));
        } else if ("sqrt".equals(key)) {
            display.setText(current + "sqrt(");
        } else {
            display.setText(current + key);
            display.setSelection(display.getText().length());
        }
    }
}
