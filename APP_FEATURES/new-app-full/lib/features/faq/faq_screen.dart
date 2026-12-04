import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';

class _FaqItem {
  const _FaqItem(this.question, this.answer);

  final String question;
  final String answer;
}

class _FaqCategory {
  const _FaqCategory(this.title, this.items);

  final String title;
  final List<_FaqItem> items;
}

const _categories = <_FaqCategory>[
  _FaqCategory('Account and activation', [
    _FaqItem(
      'How do I activate my account?',
      'Open Profile, tap Activation, and enter the code from your order. '
          'In demo mode the code is 123456.',
    ),
    _FaqItem(
      'I forgot my password. What should I do?',
      'Use Forgot password on the sign-in screen to open the reset page.',
    ),
    _FaqItem(
      'Can I use one account on two phones?',
      'The original app binds activation to a device id. Contact support if '
          'you change devices.',
    ),
  ]),
  _FaqCategory('Exams and practice', [
    _FaqItem(
      'How is the JAMB score calculated?',
      'The recovered formula is round(correct / total x 400). A full exam has '
          '60 English questions plus 40 from your other subjects.',
    ),
    _FaqItem(
      'What is the difference between practice and exam?',
      'Practice uses 20 questions and 35 minutes. A full exam uses 100 '
          'questions and 2 hours.',
    ),
    _FaqItem(
      'Can I review my answers?',
      'Yes. After submitting, open Review answers on the result screen.',
    ),
  ]),
  _FaqCategory('News, notifications and payments', [
    _FaqItem(
      'Where do I find news and events?',
      'Use the News tab. It loads /api/blog and /api/events and opens articles '
          'in the in-app reader.',
    ),
    _FaqItem(
      'How do notifications work?',
      'The notification centre stores in-app messages and can show a badge. '
          'Connect Firebase Cloud Messaging for real push delivery.',
    ),
    _FaqItem(
      'Which payment methods are supported?',
      'The reusable app includes Google Pay/Wallet, Flutterwave, Paystack and '
          'bank transfer entry points. Create the checkout on your backend.',
    ),
  ]),
];

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  Future<void> _ask() async {
    final question = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ask a question'),
        content: TextField(
          controller: question,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Type your question',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Demo: connect the FAQ endpoint to submit the question.',
                  ),
                ),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
    question.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('FAQ / Q&A')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            gradient: AppColors.lavenderGradient,
            child: Row(
              children: [
                const Icon(Icons.help_outline, color: AppColors.indigo),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Answers from the original help centre, plus a demo '
                    'question form.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ..._categories.map(
            (category) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  title: Text(category.title),
                  subtitle: Text('${category.items.length} questions'),
                  children: category.items
                      .map(
                        (item) => ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          title: Text(
                            item.question,
                            style: theme.textTheme.bodyMedium,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            14,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                item.answer,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _ask,
            icon: const Icon(Icons.edit_note),
            label: const Text('Ask a question'),
          ),
        ],
      ),
    );
  }
}
