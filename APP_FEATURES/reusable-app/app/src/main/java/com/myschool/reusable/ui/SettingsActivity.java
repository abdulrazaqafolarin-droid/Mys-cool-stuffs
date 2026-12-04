package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.feature.QuestionSyncRepository;
import com.myschool.reusable.feature.SettingsRepository;

/** Settings: sync the question bank, check updates, logout. */
public class SettingsActivity extends Activity {

    private SettingsRepository settings;
    private TextView status;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        settings = new SettingsRepository(this);
        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Settings"));
        Ui.add(root, Ui.body(this, "Version: " + settings.currentVersion()
                + "\nLast sync: " + settings.lastSyncDate()));
        status = Ui.body(this, "");
        progress = Ui.spinner(this);
        Ui.add(root, status);
        Ui.add(root, progress);

        Ui.add(root, Ui.button(this, "Sync question bank", new View.OnClickListener() {
            @Override public void onClick(View v) { sync(); }
        }));
        Ui.add(root, Ui.button(this, "Check for update", new View.OnClickListener() {
            @Override public void onClick(View v) { checkUpdate(); }
        }));
        Ui.add(root, Ui.button(this, "Logout", new View.OnClickListener() {
            @Override public void onClick(View v) {
                SessionManager.get().logout();
                startActivity(new Intent(SettingsActivity.this, LoginActivity.class));
                finish();
            }
        }));
        setContentView(Ui.scroll(this, root));
    }

    private void sync() {
        progress.setVisibility(View.VISIBLE);
        status.setText("Syncing...");
        ApiClient.runAsync(new java.util.concurrent.Callable<QuestionSyncRepository.SyncResult>() {
            @Override public QuestionSyncRepository.SyncResult call() {
                return new QuestionSyncRepository(SettingsActivity.this).sync();
            }
        }, new ApiClient.Callback<QuestionSyncRepository.SyncResult>() {
            @Override public void onSuccess(QuestionSyncRepository.SyncResult r) {
                progress.setVisibility(View.GONE);
                status.setText(r.ok
                        ? "Sync complete. Added " + r.added + ", updated " + r.updated
                        + ", deleted " + r.deleted + ", refs " + r.references + "."
                        : "Sync failed: " + r.message);
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                status.setText("Sync failed: " + e.getMessage());
            }
        });
    }

    private void checkUpdate() {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<SettingsRepository.UpdateInfo>() {
            @Override public SettingsRepository.UpdateInfo call() {
                return settings.checkForUpdate();
            }
        }, new ApiClient.Callback<SettingsRepository.UpdateInfo>() {
            @Override public void onSuccess(final SettingsRepository.UpdateInfo info) {
                progress.setVisibility(View.GONE);
                if (info == null || info.version.isEmpty()) {
                    Ui.toast(SettingsActivity.this, "Could not read app details.");
                    return;
                }
                if (info.updateAvailable) {
                    new AlertDialog.Builder(SettingsActivity.this)
                            .setTitle("New App Update")
                            .setMessage("Version " + info.version + " is available (current "
                                    + info.currentVersion + ").")
                            .setPositiveButton("Download", new DialogInterface.OnClickListener() {
                                @Override public void onClick(DialogInterface d, int which) {
                                    settings.openStore(SettingsActivity.this);
                                }
                            })
                            .setNegativeButton("Later", null)
                            .show();
                } else {
                    Ui.toast(SettingsActivity.this, "You are up to date.");
                }
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(SettingsActivity.this, e.getMessage());
            }
        });
    }
}
