package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.os.Bundle;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.feature.MessageRepository;
import com.myschool.reusable.model.InboxMessage;

import java.util.List;

/** Inbox, thread view, reply, compose and sent items. */
public class InboxActivity extends Activity {

    private MessageRepository repo;
    private LinearLayout root;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new MessageRepository(this);
        root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Inbox"));
        progress = Ui.spinner(this);
        Ui.add(root, progress);
        Ui.add(root, Ui.button(this, "Compose", new View.OnClickListener() {
            @Override public void onClick(View v) { compose(); }
        }));
        Ui.add(root, Ui.button(this, "Sent items", new View.OnClickListener() {
            @Override public void onClick(View v) { sent(); }
        }));
        Ui.add(root, Ui.button(this, "Refresh", new View.OnClickListener() {
            @Override public void onClick(View v) { load(); }
        }));
        setContentView(Ui.scroll(this, root));
        load();
    }

    private void load() {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<List<InboxMessage>>() {
            @Override public List<InboxMessage> call() { return repo.inbox(50, 0, null); }
        }, new ApiClient.Callback<List<InboxMessage>>() {
            @Override public void onSuccess(List<InboxMessage> messages) {
                progress.setVisibility(View.GONE);
                render(messages);
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(InboxActivity.this, e.getMessage());
            }
        });
    }

    private void render(List<InboxMessage> messages) {
        while (root.getChildCount() > 4) root.removeViewAt(4);
        if (messages.isEmpty()) Ui.add(root, Ui.body(this, "No messages."));
        for (final InboxMessage m : messages) {
            TextView row = Ui.body(this, (m.isSystem ? "[System] " : "") + m.subject
                    + "\nFrom: " + m.sender + "  " + m.date);
            row.setPadding(0, Ui.dp(this, 10), 0, Ui.dp(this, 10));
            row.setOnClickListener(new View.OnClickListener() {
                @Override public void onClick(View v) { openThread(m); }
            });
            row.setOnLongClickListener(new View.OnLongClickListener() {
                @Override public boolean onLongClick(View v) {
                    confirmDelete(m);
                    return true;
                }
            });
            Ui.add(root, row);
        }
    }

    private void openThread(final InboxMessage message) {
        ApiClient.runAsync(new java.util.concurrent.Callable<List<InboxMessage>>() {
            @Override public List<InboxMessage> call() { return repo.inboxThread(message.id); }
        }, new ApiClient.Callback<List<InboxMessage>>() {
            @Override public void onSuccess(List<InboxMessage> thread) {
                StringBuilder sb = new StringBuilder();
                if (thread.isEmpty()) sb.append(message.message);
                for (InboxMessage t : thread) {
                    sb.append(t.sender).append("  ").append(t.date).append('\n')
                            .append(t.message).append("\n\n");
                }
                new AlertDialog.Builder(InboxActivity.this)
                        .setTitle(message.subject)
                        .setMessage(sb.toString())
                        .setPositiveButton("Reply", new DialogInterface.OnClickListener() {
                            @Override public void onClick(DialogInterface d, int which) {
                                reply(message.id);
                            }
                        })
                        .setNegativeButton("Close", null)
                        .show();
            }
            @Override public void onError(Exception e) { Ui.toast(InboxActivity.this, e.getMessage()); }
        });
    }

    private void reply(final int messageId) {
        final EditText input = Ui.input(this, "Reply", android.text.InputType.TYPE_CLASS_TEXT);
        new AlertDialog.Builder(this).setTitle("Reply").setView(input)
                .setPositiveButton("Send", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        sendAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return repo.reply(messageId, input.getText().toString());
                            }
                        });
                    }
                })
                .setNegativeButton("Cancel", null).show();
    }

    private void compose() {
        LinearLayout form = Ui.column(this);
        final EditText to = Ui.input(this, "Recipient username", android.text.InputType.TYPE_CLASS_TEXT);
        final EditText subject = Ui.input(this, "Subject", android.text.InputType.TYPE_CLASS_TEXT);
        final EditText message = Ui.input(this, "Message", android.text.InputType.TYPE_CLASS_TEXT);
        form.addView(to);
        form.addView(subject);
        form.addView(message);
        new AlertDialog.Builder(this).setTitle("Compose").setView(form)
                .setPositiveButton("Send", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        sendAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return repo.compose(to.getText().toString(),
                                        subject.getText().toString(), message.getText().toString());
                            }
                        });
                    }
                })
                .setNegativeButton("Cancel", null).show();
    }

    private void sent() {
        ApiClient.runAsync(new java.util.concurrent.Callable<List<InboxMessage>>() {
            @Override public List<InboxMessage> call() { return repo.sent(50, 0); }
        }, new ApiClient.Callback<List<InboxMessage>>() {
            @Override public void onSuccess(List<InboxMessage> messages) {
                String[] labels = new String[messages.size()];
                for (int i = 0; i < messages.size(); i++) {
                    InboxMessage m = messages.get(i);
                    labels[i] = m.subject + " -> " + m.sender + "  " + m.date;
                }
                new AlertDialog.Builder(InboxActivity.this)
                        .setTitle("Sent items")
                        .setItems(labels, null)
                        .setPositiveButton("Close", null)
                        .show();
            }
            @Override public void onError(Exception e) { Ui.toast(InboxActivity.this, e.getMessage()); }
        });
    }

    private void sendAsync(java.util.concurrent.Callable<ApiResponse> work) {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(work, new ApiClient.Callback<ApiResponse>() {
            @Override public void onSuccess(ApiResponse response) {
                progress.setVisibility(View.GONE);
                if (response.ok) {
                    Ui.toast(InboxActivity.this, "Message sent.");
                    load();
                } else {
                    Ui.alert(InboxActivity.this, "Message", response.message);
                }
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(InboxActivity.this, e.getMessage());
            }
        });
    }

    private void confirmDelete(final InboxMessage message) {
        new AlertDialog.Builder(this)
                .setTitle("Delete message?")
                .setMessage(message.subject)
                .setPositiveButton("Delete", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        progress.setVisibility(View.VISIBLE);
                        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return repo.deleteInbox(message.id);
                            }
                        }, new ApiClient.Callback<ApiResponse>() {
                            @Override public void onSuccess(ApiResponse r) {
                                progress.setVisibility(View.GONE);
                                Ui.toast(InboxActivity.this, r.ok ? "Deleted." : r.message);
                                if (r.ok) load();
                            }
                            @Override public void onError(Exception e) {
                                progress.setVisibility(View.GONE);
                                Ui.toast(InboxActivity.this, e.getMessage());
                            }
                        });
                    }
                })
                .setNegativeButton("Cancel", null)
                .show();
    }
}
