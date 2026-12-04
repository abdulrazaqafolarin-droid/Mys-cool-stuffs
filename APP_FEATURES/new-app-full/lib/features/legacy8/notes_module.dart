import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class NoteSubject {
  const NoteSubject({required this.id, required this.name, this.topicCount});

  final String id;
  final String name;
  final int? topicCount;

  factory NoteSubject.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return NoteSubject(
      id: pick(['id', 'subject_id']).toString(),
      name: pick(['name', 'title', 'subject']),
      topicCount: int.tryParse(pick(['topics', 'topic_count'])) ?? 0,
    );
  }
}

class NoteTopic {
  const NoteTopic({
    required this.id,
    required this.title,
    this.content,
  });

  final String id;
  final String title;
  final String? content;

  factory NoteTopic.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return NoteTopic(
      id: pick(['id', 'topic_id']).toString(),
      title: pick(['title', 'name', 'topic']),
      content: pick(['content', 'body', 'text']),
    );
  }
}

/// Repository for `/api/classroom/v2/topic` and related endpoints.
class NotesRepository {
  NotesRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<NoteSubject>> subjects() async {
    if (demoMode) return _demoSubjects();
    final data = await api.getList(
      Legacy8Endpoints.subjects,
      legacyQuery(limit: 100, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => NoteSubject.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<NoteTopic>> topics(String subjectId) async {
    if (demoMode) return _demoTopics();
    final data = await api.getList(
      Legacy8Endpoints.topics,
      legacyQuery(limit: 100, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => NoteTopic.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static List<NoteSubject> _demoSubjects() {
    return const [
      NoteSubject(id: '1', name: 'Mathematics', topicCount: 24),
      NoteSubject(id: '2', name: 'English', topicCount: 18),
      NoteSubject(id: '3', name: 'Physics', topicCount: 16),
    ];
  }

  static List<NoteTopic> _demoTopics() {
    return const [
      NoteTopic(id: '1', title: 'Algebra basics', content: 'Algebra uses letters...'),
      NoteTopic(id: '2', title: 'Quadratic equations', content: 'A quadratic has...'),
    ];
  }
}

/// Lesson notes subject list (`/study/notes/subjects`).
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.repository});

  final NotesRepository repository;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<NoteSubject>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.subjects();
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson Notes')),
      body: items == null && _error == null
          ? const FeedSkeleton()
          : _error != null && (items == null || items.isEmpty)
              ? ErrorState(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  child: items == null || items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 48),
                            EmptyState(
                              icon: Icons.notes_outlined,
                              title: 'No subjects yet',
                              message: 'Notes will appear here.',
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final subject = items[index];
                            return AppCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => NoteTopicsScreen(
                                      repository: widget.repository,
                                      subject: subject,
                                    ),
                                  ),
                                );
                              },
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(subject.name),
                                trailing: subject.topicCount == null
                                    ? null
                                    : Text('${subject.topicCount} topics'),
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}

/// Topic list and content (`/study/notes/content/:topic_id/:topic_title`).
class NoteTopicsScreen extends StatefulWidget {
  const NoteTopicsScreen({
    super.key,
    required this.repository,
    required this.subject,
  });

  final NotesRepository repository;
  final NoteSubject subject;

  @override
  State<NoteTopicsScreen> createState() => _NoteTopicsScreenState();
}

class _NoteTopicsScreenState extends State<NoteTopicsScreen> {
  List<NoteTopic>? _topics;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final topics = await widget.repository.topics(widget.subject.id);
      if (!mounted) return;
      setState(() {
        _topics = topics;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _topics = const [];
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final topics = _topics;
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject.name)),
      body: topics == null && _error == null
          ? const FeedSkeleton()
          : _error != null && (topics == null || topics.isEmpty)
              ? ErrorState(message: _error!, onRetry: _load)
              : topics == null || topics.isEmpty
                  ? const EmptyState(
                      icon: Icons.topic_outlined,
                      title: 'No topics yet',
                      message: 'Topic content will appear here.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: topics.length,
                      itemBuilder: (context, index) {
                        final topic = topics[index];
                        return AppCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(topic.title),
                            subtitle: topic.content == null
                                ? null
                                : Text(
                                    topic.content!,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                          ),
                        );
                      },
                    ),
    );
  }
}

class NotesModule {
  NotesModule._();

  static const String route = Legacy8Routes.notesSubjects;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return NotesScreen(repository: NotesRepository(api: api, demoMode: demoMode));
  }
}
