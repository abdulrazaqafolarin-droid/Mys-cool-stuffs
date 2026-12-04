import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.url,
    this.date,
    this.category,
    this.summary,
  });

  final String id;
  final String title;
  final String url;
  final DateTime? date;
  final String? category;
  final String? summary;

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    final rawDate = pick(['date_posted', 'date', 'created_at', 'published_at']);
    return NewsItem(
      id: pick(['id', 'post_id']).toString(),
      title: pick(['title', 'name', 'headline']),
      url: pick(['url', 'news_url', 'link']),
      date: DateTime.tryParse(rawDate),
      category: pick(['category', 'category_name']),
      summary: pick(['summary', 'excerpt', 'description']),
    );
  }
}

/// Repository for `/api/blog/v2` and `/api/blog/v2/notifications`.
class NewsRepository {
  NewsRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<NewsItem>> posts({String? category}) async {
    if (demoMode) return _demoPosts();
    final data = await api.getList(
      '/api/blog/v2',
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => NewsItem.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<NewsItem>> notifications() async {
    if (demoMode) return _demoPosts();
    final data = await api.getList(
      '/api/blog/v2/notifications',
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => NewsItem.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static List<NewsItem> _demoPosts() {
    final now = DateTime.now();
    return [
      NewsItem(
        id: '1',
        title: 'JAMB announces UTME registration dates',
        url: 'https://myschool.ng/',
        date: now.subtract(const Duration(hours: 2)),
        category: 'JAMB',
        summary: 'Registration opens next week and closes in six weeks.',
      ),
      NewsItem(
        id: '2',
        title: 'How to choose the right course',
        url: 'https://myschool.ng/',
        date: now.subtract(const Duration(days: 1)),
        category: 'Guide',
        summary: 'A quick checklist for choosing a course and school.',
      ),
      NewsItem(
        id: '3',
        title: 'Post-UTME screening documents',
        url: 'https://myschool.ng/',
        date: now.subtract(const Duration(days: 3)),
        category: 'Post-UTME',
        summary: 'Five documents you should upload early.',
      ),
    ];
  }
}

/// News screen using the recovered 8.2.2/8.2.3 `/api/blog/v2` contract.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key, required this.repository});

  final NewsRepository repository;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<NewsItem>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.posts();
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
      appBar: AppBar(title: const Text('News')),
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
                              icon: Icons.newspaper_outlined,
                              title: 'No news yet',
                              message: 'Posts will appear here.',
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
                            final item = items[index];
                            return AppCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        NewsDetailScreen(item: item),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (item.category?.isNotEmpty ?? false)
                                    Text(
                                      item.category!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  if (item.summary?.isNotEmpty ?? false)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        item.summary!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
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

/// In-app article reader (`view_source=mobile`).
class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key, required this.item});

  final NewsItem item;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  WebViewController? _controller;
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.url.isNotEmpty) _configureWebView();
  }

  void _configureWebView() {
    final uri = Uri.tryParse(widget.item.url);
    final target = uri == null
        ? Uri.parse(widget.item.url)
        : uri.replace(
            queryParameters: {
              ...uri.queryParameters,
              'view_source': 'mobile',
            },
          );
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _loading = true;
              _hasError = false;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => _loading = false);
          },
          onWebResourceError: (_) {
            if (!mounted) return;
            setState(() {
              _loading = false;
              _hasError = true;
            });
          },
        ),
      )
      ..loadRequest(target);
  }

  Future<void> _share() async {
    await Share.share(
      '${widget.item.title}\n${widget.item.url}',
      subject: widget.item.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: widget.item.url.isEmpty ? null : _share,
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: _loading
              ? const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                  backgroundColor: AppColors.rose100,
                )
              : const SizedBox(height: 2),
        ),
      ),
      body: controller == null
          ? const EmptyState(
              icon: Icons.link_off_rounded,
              title: 'Article unavailable',
              message: 'This post does not have a readable URL.',
            )
          : _hasError
              ? ErrorState(
                  message:
                      'The article could not be loaded. Check your connection.',
                  onRetry: () {
                    setState(() => _hasError = false);
                    controller.reload();
                  },
                )
              : WebViewWidget(controller: controller),
    );
  }
}

class NewsModule {
  NewsModule._();

  static const String route = '/news';

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return NewsScreen(repository: NewsRepository(api: api, demoMode: demoMode));
  }
}
