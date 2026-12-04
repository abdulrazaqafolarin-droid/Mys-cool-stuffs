import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../exams/exam_models.dart';
import '../exams/exam_repository.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key, required this.repository});

  final ExamRepository repository;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  List<ExamSubject> _subjects = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final subjects = await widget.repository.subjects();
    if (!mounted) return;
    setState(() {
      _subjects = subjects.where((subject) => !subject.isEnglish).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study past questions')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.35,
              ),
              itemCount: _subjects.length,
              itemBuilder: (context, index) {
                final subject = _subjects[index];
                return AppCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StudySessionScreen(
                        repository: widget.repository,
                        subject: subject,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        _iconFor(subject.name),
                        color: AppColors.primary,
                        size: 26,
                      ),
                      Text(
                        subject.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        'Practice questions',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  IconData _iconFor(String name) {
    if (name.contains('Math')) return Icons.calculate_outlined;
    if (name.contains('English')) return Icons.menu_book_outlined;
    if (name.contains('Physics')) return Icons.science_outlined;
    if (name.contains('Chemistry')) return Icons.biotech_outlined;
    if (name.contains('Biology')) return Icons.eco_outlined;
    if (name.contains('Government')) return Icons.account_balance_outlined;
    if (name.contains('Economics')) return Icons.trending_up;
    return Icons.school_outlined;
  }
}

class StudySessionScreen extends StatefulWidget {
  const StudySessionScreen({
    super.key,
    required this.repository,
    required this.subject,
  });

  final ExamRepository repository;
  final ExamSubject subject;

  @override
  State<StudySessionScreen> createState() => _StudySessionScreenState();
}

class _StudySessionScreenState extends State<StudySessionScreen> {
  List<ExamQuestion>? _questions;
  int _index = 0;
  int _correct = 0;
  int? _selected;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await widget.repository.subjects();
    final english = all.firstWhere(
      (subject) => subject.isEnglish,
      orElse: () => all.first,
    );
    final config = ExamConfig(
      board: ExamBoard.custom,
      mode: ExamMode.practice,
      subjects: [english, widget.subject],
      questionCount: 10,
      duration: const Duration(minutes: 35),
    );
    final questions = await widget.repository.questions(config);
    if (!mounted) return;
    setState(() => _questions = questions);
  }

  void _check() {
    final questions = _questions;
    if (questions == null || _selected == null || _checked) return;
    setState(() {
      _checked = true;
      if (_selected == questions[_index].correctIndex) _correct += 1;
    });
  }

  void _next() {
    final questions = _questions;
    if (questions == null) return;
    if (_index + 1 >= questions.length) {
      _showComplete();
      return;
    }
    setState(() {
      _index += 1;
      _selected = null;
      _checked = false;
    });
  }

  Future<void> _showComplete() async {
    final total = _questions?.length ?? 0;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Study complete'),
        content: Text('You got $_correct out of $total correct.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _index = 0;
                _correct = 0;
                _selected = null;
                _checked = false;
              });
            },
            child: const Text('Start again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject.name)),
      body: questions == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                LinearProgressIndicator(
                  value: (_index + 1) / questions.length,
                  color: AppColors.primary,
                  backgroundColor: AppColors.outline,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question ${_index + 1} of ${questions.length}',
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          questions[_index].text,
                          style: theme.textTheme.titleMedium?.copyWith(
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...List.generate(
                          questions[_index].options.length,
                          (index) {
                            final selected = _selected == index;
                            final correct =
                                index == questions[_index].correctIndex;
                            final color = !_checked
                                ? (selected
                                    ? AppColors.primary
                                    : AppColors.outline)
                                : correct
                                    ? AppColors.success
                                    : selected
                                        ? AppColors.error
                                        : AppColors.outline;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                onTap: _checked
                                    ? null
                                    : () => setState(() => _selected = index),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.md,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: selected && !_checked
                                        ? AppColors.primarySoft
                                        : AppColors.surface,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.md,
                                    ),
                                    border: Border.all(color: color),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        String.fromCharCode(65 + index),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          questions[_index].options[index],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        if (_checked) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Explanation',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            questions[_index].explanation,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FilledButton(
                      onPressed: _selected == null
                          ? null
                          : (_checked ? _next : _check),
                      child: Text(_checked ? 'Next' : 'Check answer'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
