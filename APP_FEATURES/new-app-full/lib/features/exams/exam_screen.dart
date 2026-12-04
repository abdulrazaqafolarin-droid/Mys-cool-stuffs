import 'dart:async';

import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import 'exam_engine.dart';
import 'exam_models.dart';
import 'exam_repository.dart';
import 'result_screen.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({
    super.key,
    required this.config,
    required this.repository,
  });

  final ExamConfig config;
  final ExamRepository repository;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  List<ExamQuestion>? _questions;
  final Map<int, int> _answers = {};
  int _index = 0;
  late int _remaining;
  Timer? _timer;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.config.duration.inSeconds;
    _load();
  }

  Future<void> _load() async {
    final questions = await widget.repository.questions(widget.config);
    if (!mounted) return;
    setState(() => _questions = questions);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remaining <= 1) {
        timer.cancel();
        setState(() => _remaining = 0);
        _finish(auto: true);
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clock {
    final minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _finish({bool auto = false}) async {
    if (_submitting) return;
    final questions = _questions;
    if (questions == null || questions.isEmpty) return;

    if (!auto) {
      final unanswered = questions.length - _answers.length;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Submit exam?'),
          content: Text(
            unanswered == 0
                ? 'You answered all ${questions.length} questions.'
                : '$unanswered question(s) are unanswered.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep going'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Submit'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    setState(() => _submitting = true);
    _timer?.cancel();
    final elapsed = Duration(
      seconds: widget.config.duration.inSeconds - _remaining,
    );
    final result = ExamEngine.evaluate(
      config: widget.config,
      questions: questions,
      answers: _answers,
      elapsed: elapsed,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          config: widget.config,
          result: result,
          repository: widget.repository,
        ),
      ),
    );
  }

  void _openPalette() {
    final questions = _questions;
    if (questions == null) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question palette',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final answered = _answers.containsKey(questions[index].id);
                  final current = index == _index;
                  return InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _index = index);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: current
                            ? AppColors.ink
                            : answered
                                ? AppColors.primary
                                : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: current || answered
                              ? Colors.white
                              : AppColors.inkMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _move(int delta) {
    final questions = _questions;
    if (questions == null) return;
    final next = _index + delta;
    if (next < 0 || next >= questions.length) return;
    setState(() => _index = next);
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    final theme = Theme.of(context);
    final urgent = _remaining < 300;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.config.boardLabel} ${widget.config.modeLabel}'),
        actions: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: urgent ? AppColors.primarySoft : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 15,
                    color: urgent ? AppColors.primary : AppColors.inkMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _clock,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: urgent ? AppColors.primary : AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: _submitting ? null : () => _finish(),
            icon: const Icon(Icons.check_circle_outline),
            tooltip: 'Submit',
          ),
        ],
      ),
      body: questions == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                LinearProgressIndicator(
                  value:
                      questions.isEmpty ? 0 : (_index + 1) / questions.length,
                  color: AppColors.primary,
                  backgroundColor: AppColors.outline,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: _QuestionBody(
                      question: questions[_index],
                      selected: _answers[questions[_index].id],
                      number: _index + 1,
                      total: questions.length,
                      onSelect: (value) => setState(
                        () => _answers[questions[_index].id] = value,
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Row(
                      children: [
                        OutlinedButton(
                          onPressed: _index == 0 ? null : () => _move(-1),
                          child: const Text('Previous'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Center(
                            child: Text(
                              '${_index + 1} of ${questions.length}',
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _openPalette,
                          icon: const Icon(Icons.grid_view_outlined),
                          tooltip: 'Question palette',
                        ),
                        const SizedBox(width: 4),
                        FilledButton(
                          onPressed: _index == questions.length - 1
                              ? (_submitting ? null : () => _finish())
                              : () => _move(1),
                          child: Text(
                            _index == questions.length - 1 ? 'Submit' : 'Next',
                          ),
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

class _QuestionBody extends StatelessWidget {
  const _QuestionBody({
    required this.question,
    required this.selected,
    required this.number,
    required this.total,
    required this.onSelect,
  });

  final ExamQuestion question;
  final int? selected;
  final int number;
  final int total;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                question.subjectName,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDeep,
                ),
              ),
            ),
            const Spacer(),
            Text(
              'Question $number / $total',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          question.text,
          style: theme.textTheme.titleMedium?.copyWith(height: 1.45),
        ),
        const SizedBox(height: 18),
        ...List.generate(question.options.length, (index) {
          final isSelected = selected == index;
          final letter = String.fromCharCode(65 + index);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => onSelect(index),
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primarySoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.outline,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        letter,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        question.options[index],
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
