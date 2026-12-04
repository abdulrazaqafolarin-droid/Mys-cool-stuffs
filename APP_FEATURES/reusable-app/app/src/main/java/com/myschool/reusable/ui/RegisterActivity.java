package com.myschool.reusable.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.core.Validation;
import com.myschool.reusable.feature.AuthRepository;
import com.myschool.reusable.model.User;

/** Registration form matching RegisterActivity / UserFunctions.register. */
public class RegisterActivity extends Activity {

    private EditText first, last, email, phone, username, password;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        SessionManager.init(getApplicationContext());

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Create account"));
        first = Ui.input(this, "First name", android.text.InputType.TYPE_CLASS_TEXT);
        last = Ui.input(this, "Last name", android.text.InputType.TYPE_CLASS_TEXT);
        email = Ui.input(this, "E-mail", android.text.InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);
        phone = Ui.input(this, "Phone", android.text.InputType.TYPE_CLASS_PHONE);
        username = Ui.input(this, "Username", android.text.InputType.TYPE_CLASS_TEXT);
        password = Ui.password(this, "Password");
        progress = Ui.spinner(this);
        Ui.add(root, first);
        Ui.add(root, last);
        Ui.add(root, email);
        Ui.add(root, phone);
        Ui.add(root, username);
        Ui.add(root, password);
        Ui.add(root, progress);
        Ui.add(root, Ui.button(this, "Register", new View.OnClickListener() {
            @Override public void onClick(View v) { register(); }
        }));
        setContentView(Ui.scroll(this, root));
    }

    private void register() {
        User user = new User();
        user.first_name = first.getText().toString().trim();
        user.last_name = last.getText().toString().trim();
        user.email = email.getText().toString().trim();
        user.phone = phone.getText().toString().trim();
        user.username = username.getText().toString().trim();
        final String pass = password.getText().toString();

        if (user.first_name.isEmpty() || user.last_name.isEmpty()) {
            Ui.toast(this, "Enter your first and last name."); return;
        }
        if (!Validation.isEmail(user.email)) { Ui.toast(this, "Enter a valid e-mail."); return; }
        if (!Validation.isPhone(user.phone)) { Ui.toast(this, "Enter a valid phone number."); return; }
        if (!Validation.isUsername(user.username)) { Ui.toast(this, "Username is too short."); return; }
        if (!Validation.isPassword(pass)) { Ui.toast(this, "Password is too short."); return; }

        final User payload = user;
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
            @Override public ApiResponse call() {
                return new AuthRepository(RegisterActivity.this).register(payload, pass);
            }
        }, new ApiClient.Callback<ApiResponse>() {
            @Override public void onSuccess(ApiResponse r) {
                progress.setVisibility(View.GONE);
                if (r.ok) {
                    startActivity(new Intent(RegisterActivity.this, DashboardActivity.class));
                    finish();
                } else {
                    Ui.alert(RegisterActivity.this, "Registration failed", r.message);
                }
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(RegisterActivity.this, e.getMessage());
            }
        });
    }
}
