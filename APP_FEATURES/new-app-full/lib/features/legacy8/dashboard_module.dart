import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class DashboardCard {
  const DashboardCard({
    required this.id,
    required this.title,
    this.subtitle,
    this.route,
    this.icon,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? route;
  final IconData? icon;

  factory DashboardCard.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return DashboardCard(
      id: pick(['id', 'card_id']).toString(),
      title: pick(['title', 'name']),
      subtitle: pick(['subtitle', 'description', 'summary']),
      route: pick(['route', 'link', 'url']),
    );
  }
}

/// Repository for `/api/app/home` and `/api/desktop-home-feeds`.
class DashboardRepository {
  DashboardRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<DashboardCard>> cards() async {
    if (demoMode) return _demoCards();
    final data = await api.getList(
      Legacy8Endpoints.home,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => DashboardCard.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static List<DashboardCard> _demoCards() {
    return const [
      DashboardCard(
        id: '1',
        title: 'Continue studying',
        subtitle: 'You are 12 questions into Algebra.',
        icon: Icons.menu_book_outlined,
      ),
      DashboardCard(
        id: '2',
        title: 'Performance',
        subtitle: 'Last practice: 78%',
        icon: Icons.insights_outlined,
      ),
      DashboardCard(
        id: '3',
        title: 'Leaderboard',
        subtitle: 'You are 4th this week.',
        icon: Icons.leaderboard_outlined,
      ),
      DashboardCard(
        id: '4',
        title: 'Store',
        subtitle: 'New past-question bundle available.',
        icon: Icons.storefront_outlined,
      ),
    ];
  }
}

/// Dashboard screen (`/home` or `/main/:tab`).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.repository});

  final DashboardRepository repository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<DashboardCard>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.cards();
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
      appBar: AppBar(title: const Text('Dashboard')),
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
                              icon: Icons.dashboard_outlined,
                              title: 'No dashboard cards yet',
                              message: 'Cards will appear here.',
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
                            final card = items[index];
                            return AppCard(
                              child: Row(
                                children: [
                                  Icon(
                                    card.icon ?? Icons.dashboard_outlined,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          card.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                        if (card.subtitle?.isNotEmpty ??
                                            false)
                                          Text(
                                            card.subtitle!,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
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

class DashboardModule {
  DashboardModule._();

  static const String route = Legacy8Routes.home;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return DashboardScreen(
      repository: DashboardRepository(api: api, demoMode: demoMode),
    );
  }
}
