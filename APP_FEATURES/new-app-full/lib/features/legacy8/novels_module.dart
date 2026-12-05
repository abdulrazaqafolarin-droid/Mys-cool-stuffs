import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

/// A novel entry in the 8.2.2 "Novels" section.
///
/// The live API returns 90+ titles from `/api/classroom/novels`. It does not
/// return full novel text; the chapter records are revision summaries.
class NovelSummary {
  const NovelSummary({
    required this.id,
    required this.title,
    this.author,
    this.cover,
    this.description,
    this.chapterCount = 0,
    this.subjectId,
    this.isCurrent = false,
    this.examTypes,
  });

  final String id;
  final String title;
  final String? author;
  final String? cover;
  final String? description;
  final int chapterCount;
  final int? subjectId;
  final bool isCurrent;
  final String? examTypes;

  /// The API stores just the filename; covers live under
  /// `https://myschool.ng/storage/novels/`.
  String? get imageUrl {
    final value = cover;
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    return 'https://myschool.ng/storage/novels/$value';
  }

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

    final rawExamTypes = json['exam_types'];
    return NovelSummary(
      id: pick(['id', 'novel_id', 'uuid']).toString(),
      title: pick(['title', 'name', 'novel_title']),
      author: pick(['author', 'author_name']),
      cover: pick(['cover', 'image', 'image_url', 'cover_image', 'thumbnail']),
      description: pick(['description', 'description_text', 'summary', 'about']),
      chapterCount:
          int.tryParse(pick(['chapters', 'chapter_count', 'num_chapters'])) ?? 0,
      subjectId: int.tryParse(pick(['subject_id'])),
      isCurrent: pick(['is_current']).toString() == '1' ||
          pick(['is_current']).toString().toLowerCase() == 'true',
      examTypes: rawExamTypes?.toString(),
    );
  }
}

class NovelChapter {
  const NovelChapter({
    required this.id,
    required this.title,
    this.novelId = '',
    this.content,
    this.order = 0,
    this.isFree = false,
  });

  final String id;
  final String title;
  final String novelId;
  final String? content;
  final int order;
  final bool isFree;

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

    final free = pick(['is_free']).toLowerCase();
    return NovelChapter(
      id: pick(['id', 'chapter_id']).toString(),
      title: pick(['title', 'name', 'chapter_title']),
      novelId: pick(['novel_id', 'novelId']).toString(),
      content: pick([
        'description',
        'description_text',
        'description_html',
        'content',
        'body',
        'text',
        'summary',
      ]),
      order: int.tryParse(pick(['order', 'chapter_number', 'number'])) ?? 0,
      isFree: free == '1' || free == 'true',
    );
  }
}

/// Converts the API's small HTML fragments into readable text without adding
/// a rendering dependency. The live API uses `<p>`, `<br>`, `<strong>` and
/// a few entities.
String novelText(String? input) {
  if (input == null || input.isEmpty) return '';
  var text = input
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'</li\s*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
  text = text.replaceAll(RegExp(r'[ \t]+\n'), '\n');
  text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return text.trim();
}

/// Repository for the recovered `/api/classroom/novels` and
/// `/api/classroom/novels/chapters` endpoints.
class NovelsRepository {
  NovelsRepository({
    required this.api,
    this.demoMode = false,
    this.assetPath,
  });

  final ApiClient api;
  final bool demoMode;

  /// Optional bundled JSON produced by `tools/fetch_novels.py`.
  /// Accepts either `novels_combined.json` or the raw `/api/classroom/novels`
  /// response. Add it to `pubspec.yaml` under `flutter.assets` first.
  final String? assetPath;

  Future<List<Map<String, dynamic>>> _assetRows() async {
    final path = assetPath;
    if (path == null || path.isEmpty) return const [];
    try {
      final raw = await rootBundle.loadString(path);
      final decoded = jsonDecode(raw);
      final list = decoded is Map ? decoded['data'] : decoded;
      if (list is! List) return const [];
      return list
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList(growable: false);
    } catch (_) {
      // The asset is optional. A missing or malformed file should not break
      // the demo build; fall back to the small built-in sample.
      return const [];
    }
  }

  Future<List<NovelSummary>> _assetNovels() async {
    final rows = await _assetRows();
    if (rows.isEmpty) return _demoNovels();
    return rows.map((row) {
      final copy = Map<String, dynamic>.from(row);
      final chapters = copy['chapters'];
      if (chapters is List) copy['chapter_count'] = chapters.length;
      return NovelSummary.fromJson(copy);
    }).toList(growable: false);
  }

  Future<List<NovelChapter>> _assetChapters(String novelId) async {
    final rows = await _assetRows();
    if (rows.isEmpty) return _demoChapters(novelId);
    Map<String, dynamic>? novel;
    for (final row in rows) {
      if (row['id']?.toString() == novelId) {
        novel = row;
        break;
      }
    }
    if (novel == null) return const [];
    final chapters = novel['chapters'];
    if (chapters is! List) return const [];
    return chapters
        .whereType<Map>()
        .map((row) => NovelChapter.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<NovelSummary>> novels() async {
    if (demoMode) {
      if (assetPath != null && assetPath!.isNotEmpty) {
        return _assetNovels();
      }
      return _demoNovels();
    }
    final data = await api.getList(
      Legacy8Endpoints.novels,
      legacyQuery(limit: 200, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => NovelSummary.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  /// The chapters endpoint returns every chapter in one response and ignores
  /// `novel_id`, so filtering happens locally.
  Future<List<NovelChapter>> chapters(String novelId) async {
    if (demoMode) {
      if (assetPath != null && assetPath!.isNotEmpty) {
        return _assetChapters(novelId);
      }
      return _demoChapters(novelId);
    }
    final data = await api.getList(
      Legacy8Endpoints.novelChapters,
      legacyQuery(limit: 500, source: 'mobile'),
    );
    final all = data
        .whereType<Map>()
        .map((row) => NovelChapter.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
    if (novelId.isEmpty) return all;
    return all.where((chapter) => chapter.novelId == novelId).toList(
          growable: false,
        );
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

  static List<NovelChapter> _demoChapters(String novelId) {
    return [
      NovelChapter(
        id: '1',
        title: 'The First Sign',
        novelId: novelId,
        order: 1,
        content: 'The city was quiet...',
      ),
      NovelChapter(
        id: '2',
        title: 'A Voice in the Dark',
        novelId: novelId,
        order: 2,
        content: 'She heard it again...',
      ),
      NovelChapter(
        id: '3',
        title: 'The Long Road',
        novelId: novelId,
        order: 3,
        content: 'The journey began...',
      ),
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
  String _query = '';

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
    final visible = items == null
        ? const <NovelSummary>[]
        : _query.isEmpty
            ? items
            : items
                .where(
                  (novel) =>
                      novel.title.toLowerCase().contains(_query.toLowerCase()),
                )
                .toList(growable: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Novels')),
      body: items == null && _error == null
          ? const FeedSkeleton()
          : _error != null && (items == null || items.isEmpty)
              ? ErrorState(message: _error!, onRetry: _load)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search novels',
                          isDense: true,
                        ),
                        onChanged: (value) => setState(() => _query = value),
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        color: AppColors.primary,
                        child: visible.isEmpty
                            ? ListView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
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
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(16),
                                itemCount: visible.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final novel = visible[index];
                                  return _NovelCard(
                                    novel: novel,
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
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _NovelCard extends StatelessWidget {
  const _NovelCard({required this.novel, required this.onTap});

  final NovelSummary novel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = novel.imageUrl;
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 56,
              height: 74,
              color: AppColors.rose100,
              child: imageUrl == null
                  ? const Icon(Icons.auto_stories)
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.auto_stories),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        novel.title,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (novel.isCurrent)
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
                if (novel.author?.isNotEmpty ?? false)
                  Text(
                    novel.author!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: 6),
                Text(
                  novel.description ?? '',
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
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
                      message:
                          'This title has no revision summary in the API yet.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: chapters.length,
                      itemBuilder: (context, index) {
                        final chapter = chapters[index];
                        final preview = novelText(chapter.content);
                        return AppCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => NovelChapterScreen(
                                  novel: widget.novel,
                                  chapter: chapter,
                                ),
                              ),
                            );
                          },
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(chapter.title),
                            subtitle: preview.isEmpty
                                ? null
                                : Text(
                                    preview,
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

/// Full revision summary for one chapter.
class NovelChapterScreen extends StatelessWidget {
  const NovelChapterScreen({
    super.key,
    required this.novel,
    required this.chapter,
  });

  final NovelSummary novel;
  final NovelChapter chapter;

  @override
  Widget build(BuildContext context) {
    final body = novelText(chapter.content);
    return Scaffold(
      appBar: AppBar(title: Text(chapter.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              novel.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Chapter ${chapter.order}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 28),
            SelectableText(
              body.isEmpty ? 'No summary available.' : body,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(height: 1.55),
            ),
            const SizedBox(height: 28),
            Text(
              'This is a revision summary. Read the complete recommended text '
              'before the exam.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Public exports for the Novels reusable module.
class NovelsModule {
  NovelsModule._();

  static const String route = Legacy8Routes.novels;

  /// Bundled catalogue generated by `tools/fetch_novels.py`.
  /// If the asset is absent, the module falls back to its small sample.
  static const String defaultAssetPath =
      'assets/novels/novels_combined.json';

  static Widget screen({
    required ApiClient api,
    bool demoMode = false,
    String? assetPath,
  }) {
    return NovelsScreen(
      repository: NovelsRepository(
        api: api,
        demoMode: demoMode,
        assetPath: assetPath ?? defaultAssetPath,
      ),
    );
  }

  static Widget detailScreen({
    required ApiClient api,
    required NovelSummary novel,
    bool demoMode = false,
    String? assetPath,
  }) {
    return NovelChaptersScreen(
      repository: NovelsRepository(
        api: api,
        demoMode: demoMode,
        assetPath: assetPath ?? defaultAssetPath,
      ),
      novel: novel,
    );
  }
}
