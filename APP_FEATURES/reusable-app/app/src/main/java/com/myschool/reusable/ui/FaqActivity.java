package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.ProgressBar;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.WebViewActivity;
import com.myschool.reusable.feature.FaqRepository;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/** FAQ categories, questions, ask, edit, delete and notification toggle. */
public class FaqActivity extends Activity {

    private FaqRepository repo;
    private final List<JSONObject> categories = new ArrayList<>();
    private int selectedCategoryId;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new FaqRepository(this);
        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "FAQ / Q&A"));
        progress = Ui.spinner(this);
        Ui.add(root, progress);
        Ui.add(root, Ui.button(this, "Ask a question", new View.OnClickListener() {
            @Override public void onClick(View v) { ask(); }
        }));
        Ui.add(root, Ui.button(this, "My questions", new View.OnClickListener() {
            @Override public void onClick(View v) { myQuestions(); }
        }));
        Ui.add(root, Ui.button(this, "Refresh categories", new View.OnClickListener() {
            @Override public void onClick(View v) { loadCategories(); }
        }));

        ListView list = new ListView(this);
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, new ArrayList<String>()));
        list.setOnItemClickListener(new AdapterView.OnItemClickListener() {
            @Override public void onItemClick(AdapterView<?> p, View v, int position, long id) {
                selectedCategoryId = categories.get(position).optInt("id",
                        categories.get(position).optInt("category_id"));
                loadCategory(selectedCategoryId);
            }
        });
        root.addView(list, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));
        this.list = list;
        setContentView(root);
        loadCategories();
    }

    private ListView list;

    private void loadCategories() {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<List<JSONObject>>() {
            @Override public List<JSONObject> call() { return repo.categories(); }
        }, new ApiClient.Callback<List<JSONObject>>() {
            @Override public void onSuccess(List<JSONObject> result) {
                progress.setVisibility(View.GONE);
                categories.clear();
                categories.addAll(result);
                List<String> titles = new ArrayList<>();
                for (JSONObject o : result) titles.add(o.optString("title", o.optString("name", "Category")));
                list.setAdapter(new ArrayAdapter<>(FaqActivity.this,
                        android.R.layout.simple_list_item_1, titles));
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(FaqActivity.this, e.getMessage());
            }
        });
    }

    private void loadCategory(int categoryId) {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<List<JSONObject>>() {
            @Override public List<JSONObject> call() { return repo.categoryItems(categoryId); }
        }, new ApiClient.Callback<List<JSONObject>>() {
            @Override public void onSuccess(final List<JSONObject> items) {
                progress.setVisibility(View.GONE);
                String[] labels = new String[items.size()];
                for (int i = 0; i < items.size(); i++) {
                    labels[i] = items.get(i).optString("question",
                            items.get(i).optString("title", "Question"));
                }
                new AlertDialog.Builder(FaqActivity.this)
                        .setTitle("Questions")
                        .setItems(labels, new DialogInterface.OnClickListener() {
                            @Override public void onClick(DialogInterface d, int which) {
                                JSONObject item = items.get(which);
                                String url = item.optString("url", "");
                                if (!url.isEmpty()) {
                                    openWeb(url, item.optString("question", "Question"));
                                } else {
                                    showQuestion(item.optInt("id", item.optInt("question_id")));
                                }
                            }
                        })
                        .setPositiveButton("Close", null)
                        .show();
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(FaqActivity.this, e.getMessage());
            }
        });
    }

    private void openWeb(String url, String title) {
        Intent i = new Intent(this, WebViewActivity.class);
        i.putExtra(WebViewActivity.EXTRA_URL, url);
        i.putExtra(WebViewActivity.EXTRA_TITLE, title);
        startActivity(i);
    }

    private void showQuestion(int questionId) {
        ApiClient.runAsync(new java.util.concurrent.Callable<JSONObject>() {
            @Override public JSONObject call() { return repo.question(questionId); }
        }, new ApiClient.Callback<JSONObject>() {
            @Override public void onSuccess(final JSONObject q) {
                if (q == null) { Ui.toast(FaqActivity.this, "Could not load question."); return; }
                String text = q.optString("question") + "\n\nAnswer:\n" + q.optString("answer");
                boolean enabled = q.optBoolean("send_notification",
                        q.optInt("send_notification", 0) == 1);
                new AlertDialog.Builder(FaqActivity.this)
                        .setTitle("Question")
                        .setMessage(text)
                        .setPositiveButton(enabled ? "Turn notification off" : "Turn notification on",
                                new DialogInterface.OnClickListener() {
                            @Override public void onClick(DialogInterface d, int which) {
                                final boolean next = !q.optBoolean("send_notification",
                                        q.optInt("send_notification", 0) == 1);
                                runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                                    @Override public ApiResponse call() {
                                        return repo.setNotification(questionId, next);
                                    }
                                }, next ? "Notification enabled." : "Notification disabled.");
                            }
                        })
                        .setNegativeButton("Close", null)
                        .show();
            }
            @Override public void onError(Exception e) { Ui.toast(FaqActivity.this, e.getMessage()); }
        });
    }

    private void ask() {
        if (selectedCategoryId <= 0) {
            Ui.toast(this, "Select a category first.");
            return;
        }
        final EditText input = Ui.input(this, "Your question", android.text.InputType.TYPE_CLASS_TEXT);
        new AlertDialog.Builder(this).setTitle("Ask a question").setView(input)
                .setPositiveButton("Submit", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return repo.ask(selectedCategoryId, input.getText().toString());
                            }
                        }, "Question submitted.");
                    }
                })
                .setNegativeButton("Cancel", null).show();
    }

    private void runAsync(java.util.concurrent.Callable<ApiResponse> work,
                          final String successMessage) {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(work, new ApiClient.Callback<ApiResponse>() {
            @Override public void onSuccess(ApiResponse r) {
                progress.setVisibility(View.GONE);
                if (r.ok) {
                    Ui.toast(FaqActivity.this, successMessage);
                } else {
                    Ui.alert(FaqActivity.this, "FAQ", r.message);
                }
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(FaqActivity.this, e.getMessage());
            }
        });
    }

    private void myQuestions() {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<List<JSONObject>>() {
            @Override public List<JSONObject> call() { return repo.userQuestions(); }
        }, new ApiClient.Callback<List<JSONObject>>() {
            @Override public void onSuccess(final List<JSONObject> items) {
                progress.setVisibility(View.GONE);
                String[] labels = new String[items.size()];
                for (int i = 0; i < items.size(); i++) {
                    labels[i] = items.get(i).optString("question", "Question");
                }
                new AlertDialog.Builder(FaqActivity.this)
                        .setTitle("My questions")
                        .setItems(labels, new DialogInterface.OnClickListener() {
                            @Override public void onClick(DialogInterface d, int which) {
                                final JSONObject item = items.get(which);
                                String url = item.optString("url", "");
                                if (!url.isEmpty()) {
                                    openWeb(url, item.optString("question", "Question"));
                                    return;
                                }
                                final int id = item.optInt("id", item.optInt("question_id"));
                                new AlertDialog.Builder(FaqActivity.this)
                                        .setTitle("Question")
                                        .setMessage(items.get(which).optString("question"))
                                        .setPositiveButton("Edit", new DialogInterface.OnClickListener() {
                                            @Override public void onClick(DialogInterface d, int w) { edit(id); }
                                        })
                                        .setNeutralButton("Delete", new DialogInterface.OnClickListener() {
                                            @Override public void onClick(DialogInterface d, int w) {
                                                runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                                                    @Override public ApiResponse call() { return repo.delete(id); }
                                                }, "Question deleted.");
                                            }
                                        })
                                        .setNegativeButton("Close", null)
                                        .show();
                            }
                        })
                        .setPositiveButton("Close", null)
                        .show();
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(FaqActivity.this, e.getMessage());
            }
        });
    }

    private void edit(final int questionId) {
        final EditText input = Ui.input(this, "Question", android.text.InputType.TYPE_CLASS_TEXT);
        new AlertDialog.Builder(this).setTitle("Edit question").setView(input)
                .setPositiveButton("Save", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return repo.edit(questionId, input.getText().toString());
                            }
                        }, "Question saved.");
                    }
                })
                .setNegativeButton("Cancel", null).show();
    }
}
