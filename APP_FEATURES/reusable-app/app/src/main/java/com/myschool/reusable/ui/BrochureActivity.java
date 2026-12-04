package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.os.Bundle;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.LinearLayout;
import android.widget.ListView;

import com.myschool.reusable.feature.BrochureRepository;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/** Faculties and their courses from the offline brochure tables. */
public class BrochureActivity extends Activity {

    private final List<JSONObject> faculties = new ArrayList<>();
    private BrochureRepository repo;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new BrochureRepository(this);
        faculties.addAll(repo.facultiesFromDb());

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Brochure"));
        Ui.add(root, Ui.body(this, "Faculties and courses."));

        List<String> titles = new ArrayList<>();
        for (JSONObject o : faculties) titles.add(o.optString("title"));
        ListView list = new ListView(this);
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, titles));
        list.setOnItemClickListener(new AdapterView.OnItemClickListener() {
            @Override public void onItemClick(AdapterView<?> p, View v, int position, long id) {
                showCourses(faculties.get(position));
            }
        });
        root.addView(list, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));
        setContentView(root);
    }

    private void showCourses(JSONObject faculty) {
        int facultyId = faculty.optInt("id", faculty.optInt("_id"));
        List<JSONObject> courses = repo.coursesForFaculty(facultyId);
        String[] labels = new String[courses.size()];
        for (int i = 0; i < courses.size(); i++) labels[i] = courses.get(i).optString("title");
        new AlertDialog.Builder(this)
                .setTitle(faculty.optString("title"))
                .setItems(labels, null)
                .setPositiveButton("Close", null)
                .show();
    }
}
