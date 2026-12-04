import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import 'brochure_module.dart';
import 'connect_module.dart';
import 'dashboard_module.dart';
import 'legacy8_core.dart';
import 'marketplace_module.dart';
import 'news_module.dart';
import 'novels_module.dart';
import 'notes_module.dart';
import 'store_module.dart';
import 'videos_module.dart';

/// Central router for the recovered 8.2.2 feature set.
///
/// Use [Legacy8Router.routeNames] when you need the exact recovered route
/// strings, or [Legacy8Router.build] to obtain a `MaterialPageRoute` for a
/// feature screen inside another Flutter app.
class Legacy8Router {
  Legacy8Router._();

  static const Map<String, String> routeNames = {
    'novels': Legacy8Routes.novels,
    'brochure': Legacy8Routes.jambBrochure,
    'notes': Legacy8Routes.notesSubjects,
    'videos': Legacy8Routes.videoLessons,
    'store': Legacy8Routes.store,
    'marketplace': Legacy8Routes.marketplace,
    'connect': Legacy8Routes.connect,
    'dashboard': Legacy8Routes.home,
    'news': '/news',
  };

  /// Build a route for a feature by key: novels, brochure, notes, videos,
  /// store, marketplace, connect, dashboard.
  static MaterialPageRoute<void> route({
    required String key,
    required ApiClient api,
    bool demoMode = false,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => screen(key: key, api: api, demoMode: demoMode),
    );
  }

  /// Build a widget for a feature by key.
  static Widget screen({
    required String key,
    required ApiClient api,
    bool demoMode = false,
  }) {
    switch (key) {
      case 'novels':
        return NovelsModule.screen(api: api, demoMode: demoMode);
      case 'brochure':
        return BrochureModule.screen(api: api, demoMode: demoMode);
      case 'notes':
        return NotesModule.screen(api: api, demoMode: demoMode);
      case 'videos':
        return VideosModule.screen(api: api, demoMode: demoMode);
      case 'store':
        return StoreModule.screen(api: api, demoMode: demoMode);
      case 'marketplace':
        return MarketplaceModule.screen(api: api, demoMode: demoMode);
      case 'connect':
        return ConnectModule.screen(api: api, demoMode: demoMode);
      case 'dashboard':
        return DashboardModule.screen(api: api, demoMode: demoMode);
      case 'news':
        return NewsModule.screen(api: api, demoMode: demoMode);
      default:
        throw ArgumentError('Unknown legacy8 feature: $key');
    }
  }
}

/// Simple launcher screen for the whole 8.2.2 feature set.
class Legacy8HubScreen extends StatelessWidget {
  const Legacy8HubScreen({
    super.key,
    required this.api,
    this.demoMode = false,
  });

  final ApiClient api;
  final bool demoMode;

  @override
  Widget build(BuildContext context) {
    final entries = [
      _Entry('Novels', Icons.auto_stories_outlined, 'novels'),
      _Entry('JAMB Brochure', Icons.school_outlined, 'brochure'),
      _Entry('Lesson Notes', Icons.notes_outlined, 'notes'),
      _Entry('Video Lessons', Icons.play_circle_outline, 'videos'),
      _Entry('MySchool Store', Icons.storefront_outlined, 'store'),
      _Entry('Marketplace', Icons.store_mall_directory_outlined, 'marketplace'),
      _Entry('Connect', Icons.forum_outlined, 'connect'),
      _Entry('Dashboard', Icons.dashboard_outlined, 'dashboard'),
      _Entry('News', Icons.newspaper_outlined, 'news'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('8.2.2 Features')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return AppCard(
            onTap: () {
              Navigator.of(context).push(
                Legacy8Router.route(
                  key: entry.key,
                  api: api,
                  demoMode: demoMode,
                ),
              );
            },
            child: Row(
              children: [
                Icon(entry.icon, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entry.title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Entry {
  const _Entry(this.title, this.icon, this.key);

  final String title;
  final IconData icon;
  final String key;
}
