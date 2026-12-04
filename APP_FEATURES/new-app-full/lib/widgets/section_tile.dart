import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import 'app_card.dart';

/// Gradient feature tile from `screen3.png`:
/// "Get Video Lessons", "POST UTME Past Questions", "Project Materials".
class SectionTile extends StatelessWidget {
  const SectionTile({
    super.key,
    required this.title,
    required this.cta,
    required this.icon,
    this.gradient = AppColors.peachGradient,
    this.iconColor = AppColors.primary,
    this.onTap,
  });

  final String title;
  final String cta;
  final IconData icon;
  final List<Color> gradient;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: gradient,
      onTap: onTap,
      shadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      cta,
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
          const SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
        ],
      ),
    );
  }
}
