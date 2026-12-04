import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/app_config.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
}

const paymentMethods = <PaymentMethod>[
  PaymentMethod(
    id: 'google_pay',
    name: 'Google Pay / Wallet',
    subtitle: 'Pay with a saved card in Google Wallet',
    icon: Icons.account_balance_wallet_outlined,
    color: Color(0xFF4285F4),
  ),
  PaymentMethod(
    id: 'flutterwave',
    name: 'Flutterwave',
    subtitle: 'Card, bank transfer or USSD',
    icon: Icons.credit_card,
    color: Color(0xFFF5A623),
  ),
  PaymentMethod(
    id: 'paystack',
    name: 'Paystack',
    subtitle: 'Card, bank or transfer',
    icon: Icons.payments_outlined,
    color: Color(0xFF00C3F7),
  ),
  PaymentMethod(
    id: 'bank_transfer',
    name: 'Bank transfer',
    subtitle: 'Pay directly to the school account',
    icon: Icons.account_balance_outlined,
    color: Color(0xFF2E7D32),
  ),
];

abstract class PaymentService {
  bool get isDemo;

  Future<Uri> checkoutUri({
    required PaymentMethod method,
    required String reference,
    required int amountKobo,
  });
}

class DemoPaymentService implements PaymentService {
  @override
  bool get isDemo => true;

  @override
  Future<Uri> checkoutUri({
    required PaymentMethod method,
    required String reference,
    required int amountKobo,
  }) async {
    throw UnsupportedError('Demo payments do not open a checkout page.');
  }
}

/// Live adapter. Point [baseUrl] at the payment page you control; never hold
/// gateway secret keys in the app. Verify the transaction on your backend.
class HttpPaymentService implements PaymentService {
  HttpPaymentService({this.baseUrl = AppConfig.baseUrl});

  final String baseUrl;

  @override
  bool get isDemo => false;

  @override
  Future<Uri> checkoutUri({
    required PaymentMethod method,
    required String reference,
    required int amountKobo,
  }) async {
    return Uri.parse('$baseUrl/payment/checkout').replace(
      queryParameters: {
        'method': method.id,
        'reference': reference,
        'amount': '$amountKobo',
        'source': AppConfig.source,
      },
    );
  }
}

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, this.service});

  final PaymentService? service;

  Future<void> _pay(BuildContext context, PaymentMethod method) async {
    final payment = service ?? DemoPaymentService();
    final reference = 'MS-${DateTime.now().millisecondsSinceEpoch}';
    if (payment.isDemo) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(method.name),
          content: const Text(
            'Demo checkout. In live mode this opens the gateway page in a '
            'secure WebView, and your backend verifies the transaction before '
            'activating the account.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            ),
          ],
        ),
      );
      return;
    }
    final uri = await payment.checkoutUri(
      method: method,
      reference: reference,
      amountKobo: 250000,
    );
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutWebView(
          title: method.name,
          url: uri.toString(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order summary', style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Activation code / PIN',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      'NGN 2,500',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Demo amount. The live amount comes from '
                  '/api/app/order_info; gateway config comes from '
                  '/api/orders/payment_config.',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Choose a method', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...paymentMethods.map(
            (method) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                onTap: () => _pay(context, method),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: method.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Icon(method.icon, color: method.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            method.name,
                            style: theme.textTheme.labelLarge,
                          ),
                          Text(
                            method.subtitle,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Never ship gateway secret keys in the app. Create the checkout '
            'on your backend and confirm the payment server-side before '
            'activating the account.',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class CheckoutWebView extends StatefulWidget {
  const CheckoutWebView({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<CheckoutWebView> createState() => _CheckoutWebViewState();
}

class _CheckoutWebViewState extends State<CheckoutWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: WebViewWidget(controller: _controller),
    );
  }
}
