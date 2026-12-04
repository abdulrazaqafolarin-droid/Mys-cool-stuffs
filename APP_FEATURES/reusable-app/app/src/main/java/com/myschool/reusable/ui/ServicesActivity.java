package com.myschool.reusable.ui;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.LinearLayout;
import android.widget.ListView;

import com.myschool.reusable.feature.ServicesRepository;

import java.util.ArrayList;
import java.util.List;

/** Agent / reseller / training-centre links. */
public class ServicesActivity extends Activity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        final ServicesRepository repo = new ServicesRepository();
        final List<ServicesRepository.ServiceItem> services = repo.services();

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Services"));
        List<String> titles = new ArrayList<>();
        for (ServicesRepository.ServiceItem s : services) titles.add(s.title);
        ListView list = new ListView(this);
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, titles));
        list.setOnItemClickListener(new AdapterView.OnItemClickListener() {
            @Override public void onItemClick(AdapterView<?> p, View v, int position, long id) {
                repo.open(ServicesActivity.this, services.get(position));
            }
        });
        root.addView(list, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));
        setContentView(root);
    }
}
