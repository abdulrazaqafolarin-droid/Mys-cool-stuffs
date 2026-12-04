import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../ai/ai_screen.dart';
import 'chat_screen.dart';
import 'leaderboard_screen.dart';

class SocialHubScreen extends StatelessWidget {
  const SocialHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Community & AI')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            gradient: AppColors.lavenderGradient,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Learn together',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Chat with other candidates, compare your rank and ask the '
                  'AI tutor for help.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SocialTile(
            title: 'Leaderboard',
            subtitle: 'Daily, weekly and challenge rankings with tiers',
            icon: Icons.emoji_events_outlined,
            color: AppColors.gold,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _SocialTile(
            title: 'Community chat',
            subtitle: 'Group and support conversations',
            icon: Icons.forum_outlined,
            color: AppColors.indigo,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChatListScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _SocialTile(
            title: 'AI tutor',
            subtitle: 'Ask about a topic, question or study plan',
            icon: Icons.auto_awesome,
            color: AppColors.primary,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AiScreen()),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Demo data is shown until the community, ranking and AI '
            'endpoints are connected.',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.inkFaint),
        ],
      ),
    );
  }
}
