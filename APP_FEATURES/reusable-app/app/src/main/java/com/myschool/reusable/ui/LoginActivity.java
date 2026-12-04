package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.core.Validation;
import com.myschool.reusable.feature.ActivationRepository;
import com.myschool.reusable.feature.AuthRepository;
import com.myschool.reusable.core.WebViewActivity;

/** Login, registration entry, activation and forgot-password. */
public class LoginActivity extends Activity {

    private EditText username;
    private EditText password;
    private ProgressBar progress;
    private AuthRepository auth;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        SessionManager.init(getApplicationContext());
        auth = new AuthRepository(this);

        if (SessionManager.get().isLoggedIn()) {
            startActivity(new Intent(this, DashboardActivity.class));
            finish();
            return;
        }

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, SessionManager.get().getCustomSettings().app_name));
        Ui.add(root, Ui.body(this, "Sign in to continue."));

        username = Ui.input(this, "Username", android.text.InputType.TYPE_CLASS_TEXT);
        password = Ui.password(this, "Password");
        progress = Ui.spinner(this);
        Ui.add(root, username);
        Ui.add(root, password);
        Ui.add(root, progress);

        Ui.add(root, Ui.button(this, "Login", new View.OnClickListener() {
            @Override public void onClick(View v) { login(); }
        }));
        Ui.add(root, Ui.button(this, "Create account", new View.OnClickListener() {
            @Override public void onClick(View v) {
                startActivity(new Intent(LoginActivity.this, RegisterActivity.class));
            }
        }));
        Ui.add(root, Ui.button(this, "Activate account", new View.OnClickListener() {
            @Override public void onClick(View v) { activationDialog(); }
        }));
        Ui.add(root, Ui.button(this, "Forgot password", new View.OnClickListener() {
            @Override public void onClick(View v) {
                Intent i = new Intent(LoginActivity.this, WebViewActivity.class);
                i.putExtra(WebViewActivity.EXTRA_URL, auth.forgotPasswordUrl());
                i.putExtra(WebViewActivity.EXTRA_TITLE, "Reset password");
                startActivity(i);
            }
        }));

        setContentView(Ui.scroll(this, root));
    }

    private void login() {
        final String u = username.getText().toString().trim();
        final String p = password.getText().toString();
        if (!Validation.isUsername(u)) { Ui.toast(this, "Enter a valid username."); return; }
        if (!Validation.isPassword(p)) { Ui.toast(this, "Password must be at least 4 characters."); return; }

        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
            @Override public ApiResponse call() { return auth.login(u, p); }
        }, new ApiClient.Callback<ApiResponse>() {
            @Override public void onSuccess(ApiResponse r) {
                progress.setVisibility(View.GONE);
                if (r.ok) {
                    startActivity(new Intent(LoginActivity.this, DashboardActivity.class));
                    finish();
                } else {
                    Ui.alert(LoginActivity.this, "Login failed",
                            r.message == null || r.message.isEmpty() ? "Check your details." : r.message);
                }
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(LoginActivity.this, e.getMessage());
            }
        });
    }

    private void activationDialog() {
        final EditText code = Ui.input(this, "Activation code", android.text.InputType.TYPE_CLASS_TEXT);
        new AlertDialog.Builder(this)
                .setTitle("Activate account")
                .setView(code)
                .setPositiveButton("Activate", new android.content.DialogInterface.OnClickListener() {
                    @Override public void onClick(android.content.DialogInterface d, int which) {
                        final String value = code.getText().toString().trim();
                        if (!Validation.isActivationCode(value)) {
                            Ui.toast(LoginActivity.this, "Enter a valid code.");
                            return;
                        }
                        progress.setVisibility(View.VISIBLE);
                        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return new ActivationRepository(LoginActivity.this).activate(value);
                            }
                        }, new ApiClient.Callback<ApiResponse>() {
                            @Override public void onSuccess(ApiResponse r) {
                                progress.setVisibility(View.GONE);
                                Ui.alert(LoginActivity.this, "Activation",
                                        r.ok ? "Account activated." : r.message);
                            }
                            @Override public void onError(Exception e) {
                                progress.setVisibility(View.GONE);
                                Ui.toast(LoginActivity.this, e.getMessage());
                            }
                        });
                    }
                })
                .setNegativeButton("Cancel", null)
                .show();
    }
}
