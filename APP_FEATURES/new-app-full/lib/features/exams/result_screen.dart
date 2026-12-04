import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import 'exam_models.dart';
import 'exam_repository.dart';
import 'exam_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.config,
    required this.result,
    required this.repository,
  });

  final ExamConfig config;
  final ExamResult result;
  final ExamRepository repository;

  void _review(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView.builder(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: result.questions.length,
          itemBuilder: (context, index) {
            final question = result.questions[index];
            final selected = result.answers[question.id];
            final correct = selected == question.correctIndex;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Q${index + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            question.subjectName,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                        Icon(
                          selected == null
                              ? Icons.remove_circle_outline
                              : correct
                                  ? Icons.check_circle
                                  : Icons.cancel,
                          size: 18,
                          color: selected == null
                              ? AppColors.inkFaint
                              : correct
                                  ? AppColors.success
                                  : AppColors.error,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(question.text),
                    const SizedBox(height: 8),
                    Text(
                      'Your answer: '
                      '${selected == null ? 'Not answered' : question.options[selected]}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: correct ? AppColors.success : AppColors.error,
                      ),
                    ),
                    Text(
                      'Correct: ${question.options[question.correctIndex]}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.success,
                      ),
                    ),
                    if (question.explanation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        question.explanation,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = result.percent;
    return Scaffold(
      appBar: AppBar(
        title: Text('${config.boardLabel} result'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          AppCard(
            child: Column(
              children: [
                SizedBox(
                  width: 170,
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: CircularProgressIndicator(
                          value: percent,
                          strokeWidth: 13,
                          backgroundColor: AppColors.outline,
                          color: AppColors.primary,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${result.gradePercent}%',
                            style: theme.textTheme.displaySmall,
                          ),
                          Text(
                            '${result.correct} of ${result.total}',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (config.isFullExam) ...[
                  Text(
                    'JAMB score',
                    style: theme.textTheme.labelMedium,
                  ),
                  Text(
                    '${result.jambScore}',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'round(${result.correct} / ${result.total} x 400)',
                    style: theme.textTheme.labelSmall,
                  ),
                ] else
                  Text(
                    'Practice complete',
                    style: theme.textTheme.titleMedium,
                  ),
                const SizedBox(height: 6),
                Text(
                  'Time used: ${_formatDuration(result.elapsed)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Correct',
                  value: '${result.correct}',
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'Wrong',
                  value: '${result.wrong}',
                  color: AppColors.error,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: 'Skipped',
                  value: '${result.unanswered}',
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Subject breakdown', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...result.subjectScores.map(
            (score) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            score.subjectName,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                        Text(
                          '${score.correct}/${score.total}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: score.percent,
                        minHeight: 7,
                        backgroundColor: AppColors.surfaceAlt,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => _review(context),
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Review answers'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ExamScreen(
                  config: config,
                  repository: repository,
                ),
              ),
            ),
            child: const Text('Try again'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to simulators'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
