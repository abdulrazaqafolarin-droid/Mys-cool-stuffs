import 'package:flutter/material.dart';

import '../data/news_repository.dart';
import '../design/app_theme.dart';
import '../models/news_item.dart';
import '../notifications/notification_center.dart';
import '../widgets/empty_state.dart';
import '../widgets/news_card.dart';
import '../widgets/notification_badge.dart';
import '../widgets/skeleton.dart';
import 'news_detail_screen.dart';
import 'notifications_screen.dart';

/// Tabbed News & Updates feed (All / News / Events).
class NewsScreen extends StatefulWidget {
  const NewsScreen({
    super.key,
    required this.repository,
    required this.notifications,
  });

  final NewsRepository repository;
  final NotificationCenter notifications;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  List<FeedItem> _items = const [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    try {
      final items = await widget.repository.combined();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await _fetch();
  }

  Future<void> _refresh() async {
    try {
      final items = await widget.repository.combined(refresh: true);
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _open(FeedItem item) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item)));
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(center: widget.notifications),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News & Updates'),
        actions: [
          ListenableBuilder(
            listenable: widget.notifications,
            builder: (context, _) => NotificationBell(
              unreadCount: widget.notifications.unreadCount,
              onTap: _openNotifications,
            ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.inkMuted,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'News'),
            Tab(text: 'Events'),
          ],
        ),
      ),
      body: _loading
          ? const FeedSkeleton()
          : _error != null && _items.isEmpty
              ? ErrorState(message: _error!, onRetry: _reload)
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _feed(_items),
                    _feed(_items.where((item) => !item.isEvent).toList()),
                    _feed(_items.where((item) => item.isEvent).toList()),
                  ],
                ),
    );
  }

  Widget _feed(List<FeedItem> items) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        color: AppColors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 48),
            EmptyState(
              icon: Icons.newspaper_outlined,
              title: 'No updates yet',
              message: 'New posts and events will appear here.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.primary,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return NewsListTile(item: item, onTap: () => _open(item));
        },
      ),
    );
  }
}
