import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

/// A novel entry in the 8.2.2 "Novels" section.
class NovelSummary {
  const NovelSummary({
    required this.id,
    required this.title,
    this.author,
    this.cover,
    this.description,
    this.chapterCount = 0,
  });

  final String id;
  final String title;
  final String? author;
  final String? cover;
  final String? description;
  final int chapterCount;

  factory NovelSummary.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return NovelSummary(
      id: pick(['id', 'novel_id', 'uuid']).toString(),
      title: pick(['title', 'name', 'novel_title']),
      author: pick(['author', 'author_name']),
      cover: pick(['cover', 'image', 'cover_image', 'thumbnail']),
      description: pick(['description', 'summary', 'about']),
      chapterCount:
          int.tryParse(pick(['chapters', 'chapter_count', 'num_chapters'])) ?? 0,
    );
  }
}

class NovelChapter {
  const NovelChapter({
    required this.id,
    required this.title,
    this.content,
    this.order = 0,
  });

  final String id;
  final String title;
  final String? content;
  final int order;

  factory NovelChapter.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return NovelChapter(
      id: pick(['id', 'chapter_id']).toString(),
      title: pick(['title', 'name', 'chapter_title']),
      content: pick(['content', 'body', 'text', 'summary']),
      order: int.tryParse(pick(['order', 'chapter_number', 'number'])) ?? 0,
    );
  }
}

/// Repository for the recovered `/api/classroom/novels` and
/// `/api/classroom/novels/chapters` endpoints.
class NovelsRepository {
  NovelsRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<NovelSummary>> novels() async {
    if (demoMode) return _demoNovels();
    final data = await api.getList(
      Legacy8Endpoints.novels,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => NovelSummary.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<NovelChapter>> chapters(String novelId) async {
    if (demoMode) return _demoChapters();
    final data = await api.getList(
      Legacy8Endpoints.novelChapters,
      legacyQuery(limit: 100, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => NovelChapter.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static List<NovelSummary> _demoNovels() {
    return const [
      NovelSummary(
        id: '1',
        title: 'The Apprenticed Sorcerer',
        author: 'Ada Obi',
        description: 'A young student discovers a hidden gift for magic.',
        chapterCount: 12,
      ),
      NovelSummary(
        id: '2',
        title: 'Lagos Nightfall',
        author: 'Tunde Akere',
        description: 'A detective follows a trail through the city at night.',
        chapterCount: 9,
      ),
      NovelSummary(
        id: '3',
        title: 'The Silent Ledger',
        author: 'Grace Mbah',
        description: 'An accountant uncovers a secret in an old ledger.',
        chapterCount: 15,
      ),
    ];
  }

  static List<NovelChapter> _demoChapters() {
    return const [
      NovelChapter(id: '1', title: 'The First Sign', order: 1, content: 'The city was quiet...'),
      NovelChapter(id: '2', title: 'A Voice in the Dark', order: 2, content: 'She heard it again...'),
      NovelChapter(id: '3', title: 'The Long Road', order: 3, content: 'The journey began...'),
    ];
  }
}

/// Main novels list screen (`/study/novels`).
class NovelsScreen extends StatefulWidget {
  const NovelsScreen({super.key, required this.repository});

  final NovelsRepository repository;

  @override
  State<NovelsScreen> createState() => _NovelsScreenState();
}

class _NovelsScreenState extends State<NovelsScreen> {
  List<NovelSummary>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.novels();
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
      appBar: AppBar(title: const Text('Novels')),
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
                              icon: Icons.menu_book_outlined,
                              title: 'No novels yet',
                              message: 'New titles will appear here.',
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final novel = items[index];
                            return AppCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => NovelChaptersScreen(
                                      repository: widget.repository,
                                      novel: novel,
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 56,
                                      height: 74,
                                      color: AppColors.rose100,
                                      child: const Icon(Icons.auto_stories),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          novel.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (novel.author?.isNotEmpty ?? false)
                                          Text(
                                            novel.author!,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        const SizedBox(height: 6),
                                        Text(
                                          novel.description ?? '',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}

/// Chapter summary screen (`/study/novels/chapter/summary`).
class NovelChaptersScreen extends StatefulWidget {
  const NovelChaptersScreen({
    super.key,
    required this.repository,
    required this.novel,
  });

  final NovelsRepository repository;
  final NovelSummary novel;

  @override
  State<NovelChaptersScreen> createState() => _NovelChaptersScreenState();
}

class _NovelChaptersScreenState extends State<NovelChaptersScreen> {
  List<NovelChapter>? _chapters;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final chapters = await widget.repository.chapters(widget.novel.id);
      if (!mounted) return;
      setState(() {
        _chapters = chapters;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _chapters = const [];
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapters = _chapters;
    return Scaffold(
      appBar: AppBar(title: Text(widget.novel.title)),
      body: chapters == null && _error == null
          ? const FeedSkeleton()
          : _error != null && (chapters == null || chapters.isEmpty)
              ? ErrorState(message: _error!, onRetry: _load)
              : chapters == null || chapters.isEmpty
                  ? const EmptyState(
                      icon: Icons.format_list_numbered,
                      title: 'No chapters yet',
                      message: 'Chapters will appear here when published.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: chapters.length,
                      itemBuilder: (context, index) {
                        final chapter = chapters[index];
                        return AppCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(chapter.title),
                            subtitle: chapter.content == null
                                ? null
                                : Text(
                                    chapter.content!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            trailing: Text('#${chapter.order}'),
                          ),
                        );
                      },
                    ),
    );
  }
}

/// Public exports for the Novels reusable module.
class NovelsModule {
  NovelsModule._();

  static const String route = Legacy8Routes.novels;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return NovelsScreen(repository: NovelsRepository(api: api, demoMode: demoMode));
  }

  static Widget detailScreen({
    required ApiClient api,
    required NovelSummary novel,
    bool demoMode = false,
  }) {
    return NovelChaptersScreen(
      repository: NovelsRepository(api: api, demoMode: demoMode),
      novel: novel,
    );
  }
}
