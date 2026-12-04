import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';

class _SubjectSyllabus {
  const _SubjectSyllabus(this.subject, this.topics);

  final String subject;
  final List<String> topics;
}

const _syllabus = <_SubjectSyllabus>[
  _SubjectSyllabus('English Language', [
    'Comprehension and summary',
    'Lexis and structure',
    'Oral English',
    'Essay writing',
    'Figures of speech',
  ]),
  _SubjectSyllabus('Mathematics', [
    'Number bases and indices',
    'Algebra and functions',
    'Geometry and trigonometry',
    'Statistics and probability',
    'Calculus',
  ]),
  _SubjectSyllabus('Physics', [
    'Measurement and units',
    'Mechanics and motion',
    'Electricity and magnetism',
    'Waves and optics',
    'Modern physics',
  ]),
  _SubjectSyllabus('Chemistry', [
    'Atomic structure',
    'Chemical bonding',
    'Stoichiometry',
    'Organic chemistry',
    'Electrochemistry',
  ]),
  _SubjectSyllabus('Biology', [
    'Cell biology',
    'Genetics and evolution',
    'Ecology',
    'Human physiology',
    'Plant biology',
  ]),
  _SubjectSyllabus('Government', [
    'Basic concepts of government',
    'Constitutional development',
    'Federalism',
    'Political parties and elections',
    'International relations',
  ]),
];

class SyllabusScreen extends StatefulWidget {
  const SyllabusScreen({super.key});

  @override
  State<SyllabusScreen> createState() => _SyllabusScreenState();
}

class _SyllabusScreenState extends State<SyllabusScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _syllabus
        .where(
          (item) =>
              _query.isEmpty ||
              item.subject.toLowerCase().contains(_query.toLowerCase()) ||
              item.topics.any(
                (topic) => topic.toLowerCase().contains(_query.toLowerCase()),
              ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Syllabus')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: const InputDecoration(
              hintText: 'Search subject or topic',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  title: Text(item.subject),
                  subtitle: Text('${item.topics.length} topics'),
                  children: item.topics
                      .map(
                        (topic) => ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: AppColors.success,
                          ),
                          title: Text(topic),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: Text('No matching syllabus topics.')),
            ),
          const SizedBox(height: 8),
          Text(
            'Demo outline. The workspace contains the full extracted JAMB and '
            'WAEC syllabus documents in SYLLABUS/.',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
