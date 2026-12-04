package com.myschool.reusable.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.RadioButton;
import android.widget.RadioGroup;

import com.myschool.reusable.core.WebViewActivity;
import com.myschool.reusable.feature.SyllabusRepository;
import com.myschool.reusable.model.Subject;

import java.util.ArrayList;
import java.util.List;

/** JAMB/WAEC syllabus list opened in the in-app web viewer. */
public class SyllabusActivity extends Activity {

    private final List<Subject> subjects = new ArrayList<>();
    private SyllabusRepository repo;
    private String examBody = "jamb";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new SyllabusRepository(this);
        subjects.addAll(repo.subjects());

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Syllabus"));
        RadioGroup group = new RadioGroup(this);
        RadioButton jamb = new RadioButton(this);
        jamb.setText("JAMB");
        jamb.setId(1);
        RadioButton waec = new RadioButton(this);
        waec.setText("WAEC");
        waec.setId(2);
        group.addView(jamb);
        group.addView(waec);
        group.check(1);
        group.setOnCheckedChangeListener(new RadioGroup.OnCheckedChangeListener() {
            @Override public void onCheckedChanged(RadioGroup g, int id) {
                examBody = id == 2 ? "waec" : "jamb";
            }
        });
        Ui.add(root, group);

        List<String> titles = new ArrayList<>();
        for (Subject s : subjects) titles.add(s.title);
        ListView list = new ListView(this);
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, titles));
        list.setOnItemClickListener(new AdapterView.OnItemClickListener() {
            @Override public void onItemClick(AdapterView<?> p, View v, int position, long id) {
                Subject subject = subjects.get(position);
                Intent i = new Intent(SyllabusActivity.this, WebViewActivity.class);
                i.putExtra(WebViewActivity.EXTRA_URL, repo.url(subject, examBody));
                i.putExtra(WebViewActivity.EXTRA_TITLE, subject.title + " syllabus");
                startActivity(i);
            }
        });
        root.addView(list, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));
        setContentView(root);
    }
}
