package com.myschool.reusable.ui;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import com.myschool.reusable.core.ApiClient;
import com.myschool.reusable.core.ApiResponse;
import com.myschool.reusable.core.SessionManager;
import com.myschool.reusable.core.WebViewActivity;
import com.myschool.reusable.feature.ActivationRepository;
import com.myschool.reusable.feature.PaymentRepository;
import com.myschool.reusable.model.OrderInfo;

/** Order info, activation code and hosted checkout. */
public class PaymentActivity extends Activity {

    private PaymentRepository repo;
    private TextView info;
    private ProgressBar progress;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        repo = new PaymentRepository(this);
        LinearLayout root = Ui.column(this);
        Ui.add(root, Ui.title(this, "Activation & payment"));
        info = Ui.body(this, "");
        progress = Ui.spinner(this);
        Ui.add(root, info);
        Ui.add(root, progress);
        Ui.add(root, Ui.button(this, "Refresh order", new View.OnClickListener() {
            @Override public void onClick(View v) { load(); }
        }));
        Ui.add(root, Ui.button(this, "Activate with code", new View.OnClickListener() {
            @Override public void onClick(View v) { activationDialog(); }
        }));
        Ui.add(root, Ui.button(this, "Pay with Paystack", pay(PaymentRepository.PAYSTACK)));
        Ui.add(root, Ui.button(this, "Pay with VoguePay", pay(PaymentRepository.VOGUEPAY)));
        Ui.add(root, Ui.button(this, "Pay with Cashenvoy", pay(PaymentRepository.CASHENVOY)));
        setContentView(Ui.scroll(this, root));
        load();
    }

    private void load() {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<OrderInfo>() {
            @Override public OrderInfo call() { return repo.orderInfo(); }
        }, new ApiClient.Callback<OrderInfo>() {
            @Override public void onSuccess(OrderInfo order) {
                progress.setVisibility(View.GONE);
                if (order == null) {
                    info.setText("Could not load order information.");
                } else {
                    info.setText("Order code: " + order.orderCode
                            + "\nAmount: " + order.activationAmount
                            + "\nStatus: " + order.status
                            + "\nActivated: " + (SessionManager.get().isAccountActivated() ? "yes" : "no"));
                }
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                info.setText("Could not load order information.");
            }
        });
    }

    private View.OnClickListener pay(final String type) {
        return new View.OnClickListener() {
            @Override public void onClick(View v) { checkout(type); }
        };
    }

    private void checkout(final String type) {
        progress.setVisibility(View.VISIBLE);
        ApiClient.runAsync(new java.util.concurrent.Callable<PaymentRepository.PaymentConfig>() {
            @Override public PaymentRepository.PaymentConfig call() {
                return repo.paymentConfig(type);
            }
        }, new ApiClient.Callback<PaymentRepository.PaymentConfig>() {
            @Override public void onSuccess(PaymentRepository.PaymentConfig config) {
                progress.setVisibility(View.GONE);
                if (config == null || !config.ok) {
                    Ui.toast(PaymentActivity.this, "Could not start payment.");
                    return;
                }
                Intent i = new Intent(PaymentActivity.this, WebViewActivity.class);
                i.putExtra(WebViewActivity.EXTRA_URL, config.checkoutUrl());
                i.putExtra(WebViewActivity.EXTRA_TITLE, "Payment");
                i.putExtra(WebViewActivity.EXTRA_PAYMENT, true);
                startActivity(i);
            }
            @Override public void onError(Exception e) {
                progress.setVisibility(View.GONE);
                Ui.toast(PaymentActivity.this, e.getMessage());
            }
        });
    }

    private void activationDialog() {
        final EditText code = Ui.input(this, "Activation code", android.text.InputType.TYPE_CLASS_TEXT);
        new AlertDialog.Builder(this).setTitle("Activate").setView(code)
                .setPositiveButton("Activate", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int which) {
                        final String value = code.getText().toString().trim();
                        progress.setVisibility(View.VISIBLE);
                        ApiClient.runAsync(new java.util.concurrent.Callable<ApiResponse>() {
                            @Override public ApiResponse call() {
                                return new ActivationRepository(PaymentActivity.this).activate(value);
                            }
                        }, new ApiClient.Callback<ApiResponse>() {
                            @Override public void onSuccess(ApiResponse r) {
                                progress.setVisibility(View.GONE);
                                Ui.alert(PaymentActivity.this, "Activation",
                                        r.ok ? "Account activated." : r.message);
                                if (r.ok) load();
                            }
                            @Override public void onError(Exception e) {
                                progress.setVisibility(View.GONE);
                                Ui.toast(PaymentActivity.this, e.getMessage());
                            }
                        });
                    }
                })
                .setNegativeButton("Cancel", null).show();
    }
}
