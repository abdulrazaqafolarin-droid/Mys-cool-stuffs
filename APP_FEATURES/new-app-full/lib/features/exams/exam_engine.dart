import 'exam_models.dart';

/// Pure scoring logic shared by all simulators.
class ExamEngine {
  const ExamEngine._();

  static ExamResult evaluate({
    required ExamConfig config,
    required List<ExamQuestion> questions,
    required Map<int, int> answers,
    required Duration elapsed,
  }) {
    var correct = 0;
    var wrong = 0;
    var unanswered = 0;

    final bySubject = <String, List<int>>{};

    for (final question in questions) {
      final selected = answers[question.id];
      final stats = bySubject.putIfAbsent(
        question.subjectName,
        () => [0, 0],
      );
      stats[1] += 1;
      if (selected == null) {
        unanswered += 1;
      } else if (selected == question.correctIndex) {
        correct += 1;
        stats[0] += 1;
      } else {
        wrong += 1;
      }
    }

    final subjectScores = bySubject.entries
        .map(
          (entry) => SubjectScore(
            subjectName: entry.key,
            correct: entry.value[0],
            total: entry.value[1],
          ),
        )
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    return ExamResult(
      correct: correct,
      wrong: wrong,
      unanswered: unanswered,
      total: questions.length,
      elapsed: elapsed,
      subjectScores: subjectScores,
      answers: Map.unmodifiable(answers),
      questions: questions,
    );
  }
}
