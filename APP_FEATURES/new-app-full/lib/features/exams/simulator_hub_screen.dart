import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/simulator_tile.dart';
import 'exam_models.dart';
import 'exam_repository.dart';
import 'exam_screen.dart';

class SimulatorHubScreen extends StatefulWidget {
  const SimulatorHubScreen({super.key, required this.repository});

  final ExamRepository repository;

  @override
  State<SimulatorHubScreen> createState() => _SimulatorHubScreenState();
}

class _SimulatorHubScreenState extends State<SimulatorHubScreen> {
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
      _subjects = subjects;
      _loading = false;
    });
  }

  Future<void> _openSetup(ExamBoard board, String title) async {
    if (_subjects.isEmpty) return;
    final config = await showModalBottomSheet<ExamConfig>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _SetupSheet(
        board: board,
        title: title,
        subjects: _subjects,
      ),
    );
    if (config == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExamScreen(
          config: config,
          repository: widget.repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Exams & Simulators')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                AppCard(
                  gradient: AppColors.roseGradient,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose your simulator',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Full exam: 60 English + 40 others, 2 hours. '
                        'Practice: 20 questions, 35 minutes. '
                        'Scoring: round(correct / total x 400).',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SimulatorTile(
                  title: 'JAMB',
                  subtitle: 'UTME-style full exam and practice',
                  icon: Icons.school_outlined,
                  accent: AppColors.primary,
                  onTap: () => _openSetup(ExamBoard.jamb, 'JAMB'),
                ),
                const SizedBox(height: 10),
                SimulatorTile(
                  title: 'WAEC',
                  subtitle: 'WASSCE-style practice',
                  icon: Icons.menu_book_outlined,
                  accent: AppColors.indigo,
                  onTap: () => _openSetup(ExamBoard.waec, 'WAEC'),
                ),
                const SizedBox(height: 10),
                SimulatorTile(
                  title: 'NECO',
                  subtitle: 'NECO-style practice',
                  icon: Icons.local_library_outlined,
                  accent: AppColors.success,
                  onTap: () => _openSetup(ExamBoard.neco, 'NECO'),
                ),
                const SizedBox(height: 10),
                SimulatorTile(
                  title: 'Challenge',
                  subtitle: '20 questions, 20 minutes',
                  icon: Icons.bolt_outlined,
                  accent: AppColors.warning,
                  onTap: () => _openSetup(ExamBoard.challenge, 'Challenge'),
                ),
                const SizedBox(height: 10),
                SimulatorTile(
                  title: 'Custom',
                  subtitle: 'Pick your own subjects and mode',
                  icon: Icons.tune_outlined,
                  accent: AppColors.inkMuted,
                  onTap: () => _openSetup(ExamBoard.custom, 'Custom'),
                ),
                const SizedBox(height: 18),
                Text(
                  'Demo questions are generated locally. Connect a licensed '
                  'question bank or the sync API for real content.',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
    );
  }
}

class _SetupSheet extends StatefulWidget {
  const _SetupSheet({
    required this.board,
    required this.title,
    required this.subjects,
  });

  final ExamBoard board;
  final String title;
  final List<ExamSubject> subjects;

  @override
  State<_SetupSheet> createState() => _SetupSheetState();
}

class _SetupSheetState extends State<_SetupSheet> {
  ExamMode _mode = ExamMode.practice;
  late final ExamSubject _english;
  late final List<ExamSubject> _others;
  final Set<int> _selected = {};

  @override
  void initState() {
    super.initState();
    _english = widget.subjects.firstWhere(
      (subject) => subject.isEnglish,
      orElse: () => widget.subjects.first,
    );
    _others =
        widget.subjects.where((subject) => subject.id != _english.id).toList();
    _selected.addAll(_others.take(3).map((subject) => subject.id));
  }

  void _start() {
    final chosen = <ExamSubject>[
      _english,
      ..._others.where((subject) => _selected.contains(subject.id)),
    ];
    if (chosen.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one other subject.')),
      );
      return;
    }
    final base = ExamConfig.preset(widget.board, _mode, widget.subjects);
    final config = ExamConfig(
      board: widget.board,
      mode: _mode,
      subjects: chosen,
      questionCount: base.questionCount,
      duration: widget.board == ExamBoard.challenge
          ? const Duration(minutes: 20)
          : base.duration,
    );
    Navigator.pop(context, config);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.title} setup', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            SegmentedButton<ExamMode>(
              segments: const [
                ButtonSegment(
                  value: ExamMode.practice,
                  label: Text('Practice'),
                  icon: Icon(Icons.timer_outlined),
                ),
                ButtonSegment(
                  value: ExamMode.exam,
                  label: Text('Full exam'),
                  icon: Icon(Icons.alarm),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (value) =>
                  setState(() => _mode = value.first),
            ),
            const SizedBox(height: 16),
            Text('English is included', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              _mode == ExamMode.exam
                  ? '60 English + 40 from your chosen subjects - 2 hours'
                  : '20 questions - 35 minutes',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text('Other subjects', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _others.map((subject) {
                final selected = _selected.contains(subject.id);
                return FilterChip(
                  label: Text(subject.name),
                  selected: selected,
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        if (_selected.length < 3) {
                          _selected.add(subject.id);
                        }
                      } else {
                        _selected.remove(subject.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose up to 3. English is always included.',
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _start,
              child:
                  Text('Start ${_mode == ExamMode.exam ? 'exam' : 'practice'}'),
            ),
          ],
        ),
      ),
    );
  }
}
