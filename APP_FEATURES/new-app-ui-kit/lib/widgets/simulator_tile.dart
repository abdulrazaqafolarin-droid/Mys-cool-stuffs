import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import 'app_card.dart';

/// Simulator entry (JAMB, WAEC, NECO, Challenge, Custom). Pass an [asset] such
/// as `assets/images/jamb-simulator.png` when the artwork is available;
/// otherwise the [icon] in a tinted circle is used.
class SimulatorTile extends StatelessWidget {
  const SimulatorTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.school_outlined,
    this.asset,
    this.accent = AppColors.primary,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? asset;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.10),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            clipBehavior: Clip.antiAlias,
            child: asset == null
                ? Icon(icon, color: accent, size: 24)
                : Padding(
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      asset!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          Icon(icon, color: accent, size: 24),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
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
