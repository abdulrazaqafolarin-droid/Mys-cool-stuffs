import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import 'ai_service.dart';

class AiMessage {
  AiMessage({required this.text, required this.mine});

  final String text;
  final bool mine;
}

class AiScreen extends StatefulWidget {
  const AiScreen({super.key, this.service});

  final AiService? service;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  late final AiService _service;
  final _composer = TextEditingController();
  final _scroll = ScrollController();
  final List<AiMessage> _messages = [
    AiMessage(
      text: 'Hi. I can explain a topic, walk through a question, or help you '
          'plan your revision. What are you working on?',
      mine: false,
    ),
  ];
  bool _busy = false;

  static const _suggestions = [
    'Explain the JAMB scoring',
    'How do I improve my Maths?',
    'What is in the news today?',
  ];

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? DemoAiService();
  }

  @override
  void dispose() {
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _composer.text).trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _messages.add(AiMessage(text: text, mine: true));
      _busy = true;
      _composer.clear();
    });
    _scrollToEnd();
    try {
      final reply = await _service.ask(text);
      if (!mounted) return;
      setState(() {
        _messages.add(AiMessage(text: reply, mine: false));
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _messages.add(AiMessage(text: error.toString(), mine: false));
        _busy = false;
      });
    }
    _scrollToEnd();
  }

  void _scrollToEnd() {
    Future<void>.delayed(const Duration(milliseconds: 80), () {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Tutor')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              itemCount: _messages.length + (_busy ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= _messages.length) {
                  return const _TypingBubble();
                }
                final message = _messages[index];
                return Align(
                  alignment: message.mine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(
                      color: message.mine
                          ? AppColors.primary
                          : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(message.mine ? 16 : 4),
                        bottomRight: Radius.circular(message.mine ? 4 : 16),
                      ),
                      boxShadow: AppShadows.soft,
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: message.mine ? Colors.white : AppColors.ink,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_messages.length <= 1)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _suggestions
                    .map(
                      (text) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(text),
                          onPressed: () => _send(text),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _composer,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Ask the tutor',
                        filled: true,
                        fillColor: theme.colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(99),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _busy ? null : () => _send(),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
