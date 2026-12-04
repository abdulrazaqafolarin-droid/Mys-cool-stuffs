import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import '../models/news_item.dart';
import '../notifications/notification_center.dart';
import '../utils/relative_time.dart';
import '../widgets/empty_state.dart';
import 'news_detail_screen.dart';

/// In-app notification centre (FCM deep-link target + local bell list).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.center});

  final NotificationCenter center;

  void _open(BuildContext context, AppNotification notification) {
    center.markRead(notification.id);
    final link = notification.deepLink;
    if (link == null || link.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NewsDetailScreen(
          item: FeedItem(
            title: notification.title,
            url: link,
            kind: notification.kind == AppNotificationKind.event
                ? FeedKind.event
                : FeedKind.news,
            date: notification.receivedAt,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: center,
      builder: (context, _) {
        final items = center.items;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              TextButton(
                onPressed: center.unreadCount == 0 ? null : center.markAllRead,
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                child: const Text('Mark all read'),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'No notifications',
                  message: 'News, events and result alerts will appear here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(indent: 72),
                  itemBuilder: (context, index) {
                    final notification = items[index];
                    return Dismissible(
                      key: ValueKey(notification.id),
                      onDismissed: (_) => center.remove(notification.id),
                      background: Container(
                        color: AppColors.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                        ),
                      ),
                      child: Material(
                        color: notification.read
                            ? Colors.transparent
                            : AppColors.primarySoft.withOpacity(0.45),
                        child: InkWell(
                          onTap: () => _open(context, notification),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _NotificationIcon(kind: notification.kind),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              notification.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.ink,
                                              ),
                                            ),
                                          ),
                                          if (!notification.read)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: AppColors.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (notification.body.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          notification.body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.inkMuted,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        relativeTime(notification.receivedAt),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.inkFaint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon({required this.kind});

  final AppNotificationKind kind;

  @override
  Widget build(BuildContext context) {
    var icon = Icons.notifications_none_rounded;
    var color = AppColors.primary;
    var background = AppColors.roseGradient;

    switch (kind) {
      case AppNotificationKind.news:
        icon = Icons.article_outlined;
        color = AppColors.primary;
        background = AppColors.roseGradient;
        break;
      case AppNotificationKind.event:
        icon = Icons.event_outlined;
        color = AppColors.indigo;
        background = AppColors.lavenderGradient;
        break;
      case AppNotificationKind.result:
        icon = Icons.emoji_events_outlined;
        color = AppColors.warning;
        background = AppColors.peachGradient;
        break;
      case AppNotificationKind.general:
        icon = Icons.notifications_none_rounded;
        color = AppColors.primary;
        background = AppColors.roseGradient;
        break;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: background,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
