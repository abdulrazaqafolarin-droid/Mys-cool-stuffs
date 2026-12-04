package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.os.Bundle;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.Spinner;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.feature.StudyRepository;
import com.myschool.reusable.model.Question;
import com.myschool.reusable.model.Subject;

import java.util.ArrayList;
import java.util.List;

/** Study/past-question browser with filters, 5-per-page navigation and search. */
public class StudyActivity extends Activity {

    private StudyRepository repo;
    private final List<Subject> subjects = new ArrayList<>();
    private final List<String> bodies = new ArrayList<>();
    private final List<String> years = new ArrayList<>();

    private Spinner subjectSpinner;
    private Spinner bodySpinner;
    private Spinner yearSpinner;
    private TextView questionView;
    private TextView pageLabel;
    private List<Question> page = new ArrayList<>();
    private int pageNumber = 1;
    private int totalPages = 1;
    private boolean binding;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new StudyRepository(this);

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Study past questions"));

        subjectSpinner = new Spinner(this);
        bodySpinner = new Spinner(this);
        yearSpinner = new Spinner(this);
        Ui.add(root, subjectSpinner);
        Ui.add(root, bodySpinner);
        Ui.add(root, yearSpinner);

        questionView = Ui.body(this, "");
        pageLabel = Ui.body(this, "");
        Ui.add(root, questionView);
        Ui.add(root, pageLabel);

        LinearLayout nav = new LinearLayout(this);
        nav.setOrientation(LinearLayout.HORIZONTAL);
        nav.addView(Ui.button(this, "Previous", new View.OnClickListener() {
            @Override public void onClick(View v) {
                if (pageNumber > 1) { pageNumber--; load(); }
            }
        }), new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1));
        nav.addView(Ui.button(this, "Next", new View.OnClickListener() {
            @Override public void onClick(View v) {
                if (pageNumber < totalPages) { pageNumber++; load(); }
            }
        }), new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1));
        Ui.add(root, nav);

        Ui.add(root, Ui.button(this, "Show answer", new View.OnClickListener() {
            @Override public void onClick(View v) { showAnswer(); }
        }));
        Ui.add(root, Ui.button(this, "Search questions", new View.OnClickListener() {
            @Override public void onClick(View v) { searchDialog(); }
        }));

        setContentView(Ui.scroll(this, root));
        bindSubjects();
    }

    private void bindSubjects() {
        subjects.clear();
        subjects.addAll(repo.subjects());
        List<String> titles = new ArrayList<>();
        for (Subject s : subjects) titles.add(s.title);
        subjectSpinner.setAdapter(new ArrayAdapter<>(this,
                android.R.layout.simple_spinner_dropdown_item, titles));
        subjectSpinner.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override public void onItemSelected(AdapterView<?> p, View v, int pos, long id) {
                if (binding) return;
                binding = true;
                bindBodies();
                binding = false;
                pageNumber = 1;
                load();
            }
            @Override public void onNothingSelected(AdapterView<?> p) { }
        });

        binding = true;
        bindBodies();
        binding = false;
        pageNumber = 1;
        load();
    }

    private void bindBodies() {
        bodies.clear();
        bodies.add("All exam bodies");
        for (String b : repo.examTypes()) {
            if (b != null && !b.trim().isEmpty() && !"others".equalsIgnoreCase(b)) bodies.add(b);
        }
        bodySpinner.setAdapter(new ArrayAdapter<>(this,
                android.R.layout.simple_spinner_dropdown_item, bodies));
        bodySpinner.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override public void onItemSelected(AdapterView<?> p, View v, int pos, long id) {
                if (binding) return;
                binding = true;
                bindYears();
                binding = false;
                pageNumber = 1;
                load();
            }
            @Override public void onNothingSelected(AdapterView<?> p) { }
        });
        binding = true;
        bindYears();
        binding = false;
    }

    private void bindYears() {
        years.clear();
        years.add("All years");
        Subject subject = selectedSubject();
        if (subject != null) years.addAll(repo.years(subject, selectedBody()));
        yearSpinner.setAdapter(new ArrayAdapter<>(this,
                android.R.layout.simple_spinner_dropdown_item, years));
        yearSpinner.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
            @Override public void onItemSelected(AdapterView<?> p, View v, int pos, long id) {
                if (binding) return;
                pageNumber = 1;
                load();
            }
            @Override public void onNothingSelected(AdapterView<?> p) { }
        });
    }

    private Subject selectedSubject() {
        int pos = subjectSpinner.getSelectedItemPosition();
        return pos >= 0 && pos < subjects.size() ? subjects.get(pos) : null;
    }

    private String selectedBody() {
        int pos = bodySpinner.getSelectedItemPosition();
        return pos <= 0 ? null : bodies.get(pos);
    }

    private String selectedYear() {
        int pos = yearSpinner.getSelectedItemPosition();
        return pos <= 0 ? null : years.get(pos);
    }

    private void load() {
        Subject subject = selectedSubject();
        if (subject == null) return;
        page = repo.page(subject, selectedBody(), selectedYear(), pageNumber);
        totalPages = repo.totalPages(subject, selectedBody(), selectedYear());
        pageLabel.setText("Page " + pageNumber + " of " + totalPages);
        if (page.isEmpty()) {
            questionView.setText("No questions for this selection.");
            return;
        }
        Question q = page.get(0);
        questionView.setText(format(q));
    }

    private String format(Question q) {
        StringBuilder sb = new StringBuilder();
        if (!q.exam_body.isEmpty() || !q.exam_year.isEmpty()) {
            sb.append(q.exam_body.toUpperCase()).append(' ').append(q.exam_year).append("\n\n");
        }
        sb.append(q.question).append("\n\n");
        String[] values = {q.option_a, q.option_b, q.option_c, q.option_d, q.option_e};
        for (int i = 0; i < values.length; i++) {
            if (values[i] == null || values[i].trim().isEmpty()) continue;
            sb.append((char) ('A' + i)).append(". ").append(values[i]).append('\n');
        }
        return sb.toString();
    }

    private void showAnswer() {
        if (page.isEmpty()) return;
        Question q = page.get(0);
        Ui.alert(this, "Answer", "Correct answer: " + q.correct_answer.toUpperCase()
                + "\n\n" + repo.explanation(q));
    }

    private void searchDialog() {
        final EditText input = Ui.input(this, "Search text", android.text.InputType.TYPE_CLASS_TEXT);
        new AlertDialog.Builder(this)
                .setTitle("Search questions")
                .setView(input)
                .setPositiveButton("Search", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        runSearch(input.getText().toString().trim());
                    }
                })
                .setNegativeButton("Cancel", null)
                .show();
    }

    private void runSearch(final String term) {
        if (term.isEmpty()) return;
        ApiClient.runAsync(new java.util.concurrent.Callable<List<Question>>() {
            @Override public List<Question> call() { return repo.search(term, 20); }
        }, new ApiClient.Callback<List<Question>>() {
            @Override public void onSuccess(List<Question> found) {
                if (found == null || found.isEmpty()) {
                    Ui.toast(StudyActivity.this, "No matches.");
                    return;
                }
                final List<Question> results = found;
                String[] labels = new String[results.size()];
                for (int i = 0; i < results.size(); i++) {
                    String text = results.get(i).question;
                    labels[i] = text.length() > 90 ? text.substring(0, 87) + "..." : text;
                }
                new AlertDialog.Builder(StudyActivity.this)
                        .setTitle("Results")
                        .setItems(labels, new DialogInterface.OnClickListener() {
                            @Override public void onClick(DialogInterface d, int which) {
                                Question q = results.get(which);
                                new AlertDialog.Builder(StudyActivity.this)
                                        .setTitle("Question")
                                        .setMessage(format(q) + "\n\nAnswer: "
                                                + q.correct_answer.toUpperCase() + "\n\n"
                                                + repo.explanation(q))
                                        .setPositiveButton("Close", null)
                                        .show();
                            }
                        })
                        .show();
            }
            @Override public void onError(Exception e) {
                Ui.toast(StudyActivity.this, e.getMessage());
            }
        });
    }
}
