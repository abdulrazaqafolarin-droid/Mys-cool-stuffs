import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../design/app_theme.dart';
import '../../models/news_item.dart';
import '../../screens/news_detail_screen.dart';
import '../../screens/notifications_screen.dart';
import '../../widgets/leaderboard_button.dart';
import '../../widgets/news_card.dart';
import '../../widgets/notification_badge.dart';
import '../../widgets/performance_chart_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/section_tile.dart';
import '../../widgets/stat_badge.dart';
import '../ai/ai_screen.dart';
import '../faq/faq_screen.dart';
import '../info/info_screens.dart';
import '../media/documents_screen.dart';
import '../media/video_lessons_screen.dart';
import '../social/leaderboard_screen.dart';
import '../study/calculator_screen.dart';
import '../study/study_screen.dart';
import '../study/syllabus_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenExams,
    required this.onOpenProfile,
  });

  final AppController controller;
  final VoidCallback onOpenExams;
  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FeedItem> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews({bool refresh = false}) async {
    if (refresh) setState(() => _loading = true);
    try {
      final items = await widget.controller.news.news(refresh: refresh);
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final user = controller.user;
    final theme = Theme.of(context);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting,',
              style: theme.textTheme.bodySmall,
            ),
            Text(
              user?.firstName ?? 'Student',
              style: theme.textTheme.titleLarge,
            ),
          ],
        ),
        actions: [
          NotificationBell(
            unreadCount: controller.notifications.unreadCount,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NotificationsScreen(
                  center: controller.notifications,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: widget.onOpenProfile,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary,
                child: Text(
                  user?.initials ?? '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _loadNews(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const PerformanceChartCard(),
            const SizedBox(height: 12),
            Row(
              children: [
                const PercentScoreBadge(value: '94%'),
                const SizedBox(width: 10),
                const Expanded(
                  child: ScoreCard(label: 'JAMB Score', value: '372'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LeaderboardButton(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LeaderboardScreen(),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: 'Quick access',
              action: 'See all',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SectionTile(
                    title: 'Exam simulators',
                    cta: 'Start practice',
                    icon: Icons.assignment_outlined,
                    gradient: AppColors.peachGradient,
                    onTap: widget.onOpenExams,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SectionTile(
                    title: 'Video lessons',
                    cta: 'Watch now',
                    icon: Icons.play_circle_outline,
                    gradient: AppColors.mintGradient,
                    iconColor: AppColors.success,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const VideoLessonsScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SectionTile(
                    title: 'AI tutor',
                    cta: 'Ask a question',
                    icon: Icons.auto_awesome,
                    gradient: AppColors.lavenderGradient,
                    iconColor: AppColors.indigo,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AiScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SectionTile(
                    title: 'Documents',
                    cta: 'Open files',
                    icon: Icons.folder_open_outlined,
                    gradient: AppColors.roseGradient,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DocumentsScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Study tools', action: 'All'),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.school_outlined, size: 18),
                      label: const Text('Study'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => StudyScreen(
                            repository: widget.controller.exams,
                          ),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.list_alt_outlined, size: 18),
                      label: const Text('Syllabus'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SyllabusScreen(),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.calculate_outlined, size: 18),
                      label: const Text('Calculator'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CalculatorScreen(),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.help_outline, size: 18),
                      label: const Text('FAQ'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const FaqScreen(),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('Brochure'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BrochureScreen(),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.support_agent, size: 18),
                      label: const Text('Contact'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ContactScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'News & Updates',
              action: 'Refresh',
              onAction: () => _loadNews(refresh: true),
            ),
            const SizedBox(height: 10),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Could not load news',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(_error!, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => _loadNews(refresh: true),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_items.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No news yet. Pull to refresh.'),
                ),
              )
            else
              ..._items.take(3).map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NewsCard(
                        item: item,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NewsDetailScreen(item: item),
                          ),
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
