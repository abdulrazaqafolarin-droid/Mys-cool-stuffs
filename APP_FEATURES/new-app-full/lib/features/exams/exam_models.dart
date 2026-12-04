enum ExamBoard { jamb, waec, neco, challenge, custom }

enum ExamMode { practice, exam }

class ExamSubject {
  const ExamSubject({
    required this.id,
    required this.name,
    this.isEnglish = false,
  });

  final int id;
  final String name;
  final bool isEnglish;
}

class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.text,
    required this.options,
    required this.correctIndex,
    this.explanation = '',
  });

  final int id;
  final int subjectId;
  final String subjectName;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class ExamConfig {
  const ExamConfig({
    required this.board,
    required this.mode,
    required this.subjects,
    required this.questionCount,
    required this.duration,
  });

  final ExamBoard board;
  final ExamMode mode;
  final List<ExamSubject> subjects;
  final int questionCount;
  final Duration duration;

  /// Recovered rule: a full exam is anything above 50 questions.
  bool get isFullExam => questionCount > 50;

  String get boardLabel {
    switch (board) {
      case ExamBoard.jamb:
        return 'JAMB';
      case ExamBoard.waec:
        return 'WAEC';
      case ExamBoard.neco:
        return 'NECO';
      case ExamBoard.challenge:
        return 'Challenge';
      case ExamBoard.custom:
        return 'Custom';
    }
  }

  String get modeLabel => mode == ExamMode.exam ? 'Exam' : 'Practice';

  /// Old rules: exam 60 English + 40 others, 2 h; practice 20 + 10, 35 min.
  static ExamConfig preset(
      ExamBoard board, ExamMode mode, List<ExamSubject> all) {
    final english = all.firstWhere(
      (subject) => subject.isEnglish,
      orElse: () => all.first,
    );
    final others = all.where((subject) => subject.id != english.id).toList();
    final chosen = <ExamSubject>[english, ...others.take(3)];

    if (mode == ExamMode.exam) {
      return ExamConfig(
        board: board,
        mode: mode,
        subjects: chosen,
        questionCount: 100,
        duration: const Duration(hours: 2),
      );
    }
    return ExamConfig(
      board: board,
      mode: mode,
      subjects: chosen,
      questionCount: 20,
      duration: const Duration(minutes: 35),
    );
  }
}

class SubjectScore {
  const SubjectScore({
    required this.subjectName,
    required this.correct,
    required this.total,
  });

  final String subjectName;
  final int correct;
  final int total;

  double get percent => total == 0 ? 0 : correct / total;
}

class ExamResult {
  const ExamResult({
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.total,
    required this.elapsed,
    required this.subjectScores,
    required this.answers,
    required this.questions,
  });

  final int correct;
  final int wrong;
  final int unanswered;
  final int total;
  final Duration elapsed;
  final List<SubjectScore> subjectScores;
  final Map<int, int> answers;
  final List<ExamQuestion> questions;

  double get percent => total == 0 ? 0 : correct / total;

  /// Recovered JAMB formula: round(correct / total * 400).
  int get jambScore => total == 0 ? 0 : (correct / total * 400).round();

  int get gradePercent => (percent * 100).round();
}
