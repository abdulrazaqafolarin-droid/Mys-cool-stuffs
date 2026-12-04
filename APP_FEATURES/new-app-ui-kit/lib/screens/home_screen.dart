import 'package:flutter/material.dart';

import '../data/news_repository.dart';
import '../design/app_theme.dart';
import '../models/news_item.dart';
import '../notifications/notification_center.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/leaderboard_button.dart';
import '../widgets/news_card.dart';
import '../widgets/notification_badge.dart';
import '../widgets/performance_chart_card.dart';
import '../widgets/section_header.dart';
import '../widgets/section_tile.dart';
import '../widgets/skeleton.dart';
import '../widgets/stat_badge.dart';
import 'news_detail_screen.dart';
import 'news_screen.dart';
import 'notifications_screen.dart';
import 'updates_screen.dart';

/// Dashboard reconstructed from `screen1.png` and `screen3.png`, with the
/// `screen4.png` news card and a News tab.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.notifications,
  });

  final NewsRepository repository;
  final NotificationCenter notifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  late Future<List<FeedItem>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _newsFuture = widget.repository.news();
  }

  void _reloadNews() {
    setState(() {
      _newsFuture = widget.repository.news(refresh: true);
    });
  }

  Future<void> _refreshDashboard() async {
    _reloadNews();
    try {
      await _newsFuture;
    } catch (_) {
      // The FutureBuilder renders the error state; nothing extra to do here.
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

  void _comingSoon(String label) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$label is part of the full app.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          _dashboard(context),
          NewsScreen(
            repository: widget.repository,
            notifications: widget.notifications,
          ),
          _profile(context),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: AppColors.primarySoft,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article_rounded),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _dashboard(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Text(
                'M',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text('MySchool'),
          ],
        ),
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
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDashboard,
        color: AppColors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              'Hi, Chidi 👋',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 2),
            Text(
              'Ready for today’s practice?',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            const PerformanceChartCard(),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(child: PercentScoreBadge(value: '94%')),
                SizedBox(width: 12),
                Expanded(
                  child: ScoreCard(label: 'JAMB Score', value: '372'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: LeaderboardButton(onTap: () => _comingSoon('Leaderboard')),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Explore',
              action: 'See all',
              onAction: () => _comingSoon('Explore'),
            ),
            const SizedBox(height: 12),
            SectionTile(
              title: 'Get Video Lessons',
              cta: 'Explore Lessons',
              icon: Icons.play_circle_outline_rounded,
              gradient: AppColors.peachGradient,
              onTap: () => _comingSoon('Video lessons'),
            ),
            const SizedBox(height: 12),
            SectionTile(
              title: 'POST UTME Past Questions',
              cta: 'Explore Lessons',
              icon: Icons.menu_book_outlined,
              gradient: AppColors.mintGradient,
              iconColor: AppColors.success,
              onTap: () => _comingSoon('POST UTME'),
            ),
            const SizedBox(height: 12),
            SectionTile(
              title: 'Project Materials',
              cta: 'Explore Resources',
              icon: Icons.folder_open_outlined,
              gradient: AppColors.lavenderGradient,
              iconColor: AppColors.indigo,
              onTap: () => _comingSoon('Project materials'),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'News & Updates',
              action: 'See all',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => UpdatesScreen(repository: widget.repository),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<FeedItem>>(
              future: _newsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Shimmer(child: NewsCardSkeleton());
                }
                if (snapshot.hasError) {
                  return ErrorState(
                    message: snapshot.error.toString(),
                    onRetry: _reloadNews,
                  );
                }
                final items = snapshot.data ?? const <FeedItem>[];
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.newspaper_outlined,
                    title: 'No news yet',
                    message: 'Check back soon for updates.',
                  );
                }
                return Column(
                  children: [
                    for (final item in items.take(2))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: NewsCard(item: item, onTap: () => _open(item)),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _profile(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.rose100,
              child: Icon(
                Icons.person_rounded,
                size: 36,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Chidi Okafor',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 2),
          Center(
            child: Text(
              'chidi@example.com',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 24),
          AppCard(
            child: Column(
              children: [
                _profileRow(Icons.school_outlined, 'Activation', 'Active'),
                const Divider(height: 20),
                _profileRow(
                  Icons.notifications_none_rounded,
                  'Notifications',
                  'On',
                ),
                const Divider(height: 20),
                _profileRow(Icons.dark_mode_outlined, 'Theme', 'System'),
                const Divider(height: 20),
                _profileRow(Icons.download_outlined, 'Downloads', 'PDF / DOC'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            onTap: () => _comingSoon('Log out'),
            child: const Row(
              children: [
                Icon(Icons.logout_rounded, color: AppColors.primary, size: 20),
                SizedBox(width: 12),
                Text(
                  'Log out',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.inkMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.ink),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12.5, color: AppColors.inkFaint),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: AppColors.inkFaint,
        ),
      ],
    );
  }
}
