package com.myschool.reusable.ui;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

import com.myschool.reusable.feature.ContactRepository;
import com.myschool.reusable.model.CustomSettings;

/** Contact screen: tap a phone to dial, an e-mail to compose. */
public class ContactActivity extends Activity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        final ContactRepository repo = new ContactRepository(this);
        CustomSettings settings = repo.settings();

        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Contact " + settings.company_name));
        Ui.add(root, Ui.body(this, settings.website));

        for (final String phone : repo.phones()) {
            TextView row = Ui.body(this, "Phone: " + phone);
            row.setOnClickListener(new View.OnClickListener() {
                @Override public void onClick(View v) { repo.dial(ContactActivity.this, phone); }
            });
            Ui.add(root, row);
        }
        for (final String email : repo.emails()) {
            TextView row = Ui.body(this, "E-mail: " + email);
            row.setOnClickListener(new View.OnClickListener() {
                @Override public void onClick(View v) { repo.sendEmail(ContactActivity.this, email); }
            });
            Ui.add(root, row);
        }
        Ui.add(root, Ui.button(this, "Open website", new View.OnClickListener() {
            @Override public void onClick(View v) { repo.openWebsite(ContactActivity.this); }
        }));
        setContentView(Ui.scroll(this, root));
    }
}
