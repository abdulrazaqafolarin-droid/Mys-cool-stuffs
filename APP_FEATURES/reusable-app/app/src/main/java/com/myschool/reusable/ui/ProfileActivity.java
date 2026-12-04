package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.os.Bundle;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.feature.ProfileRepository;
import com.myschool.reusable.model.User;

/** Profile view and basic edit. */
public class ProfileActivity extends Activity {

    private ProfileRepository repo;
    private TextView details;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new ProfileRepository(this);
        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Profile"));
        details = Ui.body(this, "");
        Ui.add(root, details);
        Ui.add(root, Ui.button(this, "Refresh", new View.OnClickListener() {
            @Override public void onClick(View v) { refresh(); }
        }));
        Ui.add(root, Ui.button(this, "Edit phone & e-mail", new View.OnClickListener() {
            @Override public void onClick(View v) { edit(); }
        }));
        setContentView(Ui.scroll(this, root));
        render();
    }

    private void render() {
        User u = SessionManager.get().getUser();
        if (u == null) { details.setText("Not signed in."); return; }
        details.setText("Name: " + u.fullName()
                + "\nUsername: " + u.username
                + "\nE-mail: " + u.email
                + "\nPhone: " + u.phone
                + "\nGender: " + u.gender
                + "\nSchool: " + u.schooling_status
                + "\nDepartment: " + u.department
                + "\nActivated: " + (u.isActivated() ? "yes" : "no"));
    }

    private void refresh() {
        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
            @Override public ApiResponse call() { return repo.loadProfile(); }
        }, new ApiClient.Callback<ApiResponse>() {
            @Override public void onSuccess(ApiResponse r) {
                if (r.ok) {
                    org.json.JSONObject data = r.dataObject();
                    org.json.JSONObject user = data == null ? null : data.optJSONObject("user");
                    if (user != null) {
                        SessionManager.get().setUser(User.fromLoginJson(user));
                        render();
                        Ui.toast(ProfileActivity.this, "Profile refreshed.");
                    }
                } else {
                    Ui.alert(ProfileActivity.this, "Profile", r.message);
                }
            }
            @Override public void onError(Exception e) { Ui.toast(ProfileActivity.this, e.getMessage()); }
        });
    }

    private void edit() {
        final User u = SessionManager.get().getUser();
        if (u == null) return;
        final EditText phone = Ui.input(this, "Phone", android.text.InputType.TYPE_CLASS_PHONE);
        final EditText email = Ui.input(this, "E-mail", android.text.InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);
        phone.setText(u.phone);
        email.setText(u.email);
        LinearLayout form = Ui.column(this);
        form.addView(phone);
        form.addView(email);

        new AlertDialog.Builder(this).setTitle("Edit profile").setView(form)
                .setPositiveButton("Save", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return repo.updateBasicProfile(u.first_name, u.last_name,
                                        u.display_name, phone.getText().toString(),
                                        u.username, email.getText().toString(), u.gender,
                                        "", "", "", null);
                            }
                        }, new ApiClient.Callback<ApiResponse>() {
                            @Override public void onSuccess(ApiResponse r) {
                                if (r.ok) {
                                    u.phone = phone.getText().toString();
                                    u.email = email.getText().toString();
                                    SessionManager.get().setUser(u);
                                    render();
                                    Ui.toast(ProfileActivity.this, "Profile saved.");
                                } else {
                                    Ui.alert(ProfileActivity.this, "Profile", r.message);
                                }
                            }
                            @Override public void onError(Exception e) {
                                Ui.toast(ProfileActivity.this, e.getMessage());
                            }
                        });
                    }
                })
                .setNegativeButton("Cancel", null).show();
    }
}
