import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import 'social_models.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Leaderboard'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Daily'),
              Tab(text: 'Weekly'),
              Tab(text: 'Challenge'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _LeaderboardList(period: 'Today'),
            _LeaderboardList(period: 'This week'),
            _LeaderboardList(period: 'Challenge mode'),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardList extends StatelessWidget {
  const _LeaderboardList({required this.period});

  final String period;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        AppCard(
          gradient: AppColors.lavenderGradient,
          child: Row(
            children: [
              const Icon(Icons.emoji_events, color: AppColors.indigo, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Points: 1,240 from 18 CBT',
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      '$period ranking - demo data',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...demoLeaderboard.map((entry) => _RankRow(entry: entry)),
        const SizedBox(height: 8),
        Text(
          'Tiers: gold, silver and bronze. Connect the ranking endpoint '
          '(`/api/classroom/exam_ranking`) for live positions.',
          style: theme.textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = entry.rank <= 3;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        color: top ? entry.tier.color.withOpacity(0.08) : null,
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '${entry.rank}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: top ? entry.tier.color : AppColors.inkMuted,
                ),
              ),
            ),
            CircleAvatar(
              radius: 17,
              backgroundColor: entry.tier.color,
              child: Text(
                entry.name.substring(0, 1),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: entry.tier.color.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          entry.tier.label,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: entry.tier.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${entry.points} pts - ${entry.exams} exams - '
                    'JAMB ${entry.jambScore}',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}
