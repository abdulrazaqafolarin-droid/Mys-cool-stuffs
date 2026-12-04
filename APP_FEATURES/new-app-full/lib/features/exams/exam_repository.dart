import 'dart:math';

import 'exam_models.dart';

abstract class ExamRepository {
  Future<List<ExamSubject>> subjects();

  Future<List<ExamQuestion>> questions(ExamConfig config);
}

/// Demo question bank. It generates neutral sample questions so the app runs
/// without redistributing the proprietary MySchool question bank.
///
/// Replace this with a repository backed by your licensed SQLite bank or the
/// recovered sync endpoints (`/api/classroom/...`) for real content.
class DemoExamRepository implements ExamRepository {
  DemoExamRepository();

  static const _subjects = <ExamSubject>[
    ExamSubject(id: 2, name: 'English Language', isEnglish: true),
    ExamSubject(id: 1, name: 'Mathematics'),
    ExamSubject(id: 4, name: 'Physics'),
    ExamSubject(id: 3, name: 'Chemistry'),
    ExamSubject(id: 5, name: 'Biology'),
    ExamSubject(id: 11, name: 'Government'),
    ExamSubject(id: 8, name: 'Economics'),
    ExamSubject(id: 7, name: 'Literature in English'),
    ExamSubject(id: 6, name: 'Geography'),
    ExamSubject(id: 9, name: 'Commerce'),
    ExamSubject(id: 10, name: 'Principles of Accounts'),
    ExamSubject(id: 12, name: 'CRK'),
    ExamSubject(id: 14, name: 'Agricultural Science'),
    ExamSubject(id: 16, name: 'IRK'),
    ExamSubject(id: 17, name: 'History'),
  ];

  final Random _random = Random(7);

  @override
  Future<List<ExamSubject>> subjects() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_subjects);
  }

  @override
  Future<List<ExamQuestion>> questions(ExamConfig config) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));

    final english = config.subjects.firstWhere(
      (subject) => subject.isEnglish,
      orElse: () => config.subjects.first,
    );
    final others =
        config.subjects.where((subject) => subject.id != english.id).toList();

    final total = config.questionCount;
    final englishCount = config.mode == ExamMode.exam ? 60 : total ~/ 2;
    final remaining = max(0, total - englishCount);

    final counts = <ExamSubject, int>{};
    counts[english] = englishCount;
    for (var i = 0; i < others.length; i++) {
      final base = remaining ~/ others.length;
      counts[others[i]] = base + (i < remaining % others.length ? 1 : 0);
    }

    final result = <ExamQuestion>[];
    var id = 1;
    for (final entry in counts.entries) {
      for (var i = 0; i < entry.value; i++) {
        final question = _buildQuestion(
          subject: entry.key,
          index: i,
          id: id++,
        );
        result.add(question);
      }
    }
    result.shuffle(_random);
    return result;
  }

  ExamQuestion _buildQuestion({
    required ExamSubject subject,
    required int index,
    required int id,
  }) {
    if (subject.isEnglish) {
      return _englishQuestion(subject, index, id);
    }
    if (subject.name == 'Mathematics') {
      return _mathQuestion(subject, index, id);
    }

    final options = [
      '${subject.name} option A',
      '${subject.name} option B',
      '${subject.name} option C',
      '${subject.name} option D',
    ];
    final correct = index % options.length;
    return ExamQuestion(
      id: id,
      subjectId: subject.id,
      subjectName: subject.name,
      text: 'Demo ${subject.name} question ${index + 1}: '
          'choose the correct option.',
      options: options,
      correctIndex: correct,
      explanation:
          'This is sample content. Connect a licensed question bank to load '
          'real ${subject.name} questions.',
    );
  }

  ExamQuestion _mathQuestion(ExamSubject subject, int index, int id) {
    final a = 2 + (index * 3) % 17;
    final b = 1 + (index * 5) % 13;
    final answer = a + b;
    final options = <int>[answer, answer + 1, answer - 1, answer + 3]
      ..shuffle(Random(id));
    return ExamQuestion(
      id: id,
      subjectId: subject.id,
      subjectName: subject.name,
      text: 'What is $a + $b?',
      options: options.map((value) => '$value').toList(),
      correctIndex: options.indexOf(answer),
      explanation: '$a + $b = $answer.',
    );
  }

  ExamQuestion _englishQuestion(ExamSubject subject, int index, int id) {
    const prompts = [
      (
        'Choose the correctly spelt word.',
        ['Receive', 'Recieve', 'Receeve', 'Receve'],
        0,
      ),
      (
        'Choose the correct sentence.',
        [
          'She has gone to school.',
          'She have gone to school.',
          'She has went to school.',
          'She gone to school.',
        ],
        0,
      ),
      (
        'Choose the synonym of "begin".',
        ['Start', 'End', 'Stop', 'Close'],
        0,
      ),
      (
        'Choose the antonym of "ancient".',
        ['Modern', 'Old', 'Aged', 'Past'],
        0,
      ),
    ];
    final item = prompts[index % prompts.length];
    return ExamQuestion(
      id: id,
      subjectId: subject.id,
      subjectName: subject.name,
      text: 'Demo English question ${index + 1}: ${item.$1}',
      options: List<String>.from(item.$2),
      correctIndex: item.$3,
      explanation: 'Sample English item for the reusable demo.',
    );
  }
}
