import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import '../models/news_item.dart';
import '../utils/relative_time.dart';
import 'app_card.dart';

/// News card from `screen4.png`: white rounded card, two-line title, red
/// "Read more ›" CTA and a 72×56 thumbnail on the right.
class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.item, this.onTap});

  final FeedItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = item.imageUrl;
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: AppColors.ink,
                  ),
                ),
                if (item.date != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (item.isEvent) ...[
                        const Icon(
                          Icons.event_outlined,
                          size: 13,
                          color: AppColors.inkFaint,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        relativeTime(item.date),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.inkFaint,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      item.isEvent ? 'View event' : 'Read more',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (imageUrl != null) ...[
            const SizedBox(width: 12),
            NewsThumb(url: imageUrl, isEvent: item.isEvent),
          ],
        ],
      ),
    );
  }
}

/// Compact list row used by the full feed.
class NewsListTile extends StatelessWidget {
  const NewsListTile({super.key, required this.item, this.onTap});

  final FeedItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = item.imageUrl;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl != null) ...[
            NewsThumb(
              url: imageUrl,
              isEvent: item.isEvent,
              width: 64,
              height: 64,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: item.isEvent
                            ? AppColors.lavender
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        item.isEvent ? 'Event' : 'News',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: item.isEvent
                              ? AppColors.indigo
                              : AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        relativeTime(item.date),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.inkFaint,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.inkFaint,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class NewsThumb extends StatelessWidget {
  const NewsThumb({
    super.key,
    required this.url,
    this.isEvent = false,
    this.width = 72,
    this.height = 56,
  });

  final String url;
  final bool isEvent;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(context),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return _placeholder(context);
          },
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isEvent ? AppColors.lavenderGradient : AppColors.roseGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        isEvent ? Icons.event_outlined : Icons.newspaper_rounded,
        size: 22,
        color: isEvent ? AppColors.indigo : AppColors.primary,
      ),
    );
  }
}
