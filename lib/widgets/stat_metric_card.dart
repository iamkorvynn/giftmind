import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Summary metric card used on the Stats screen and Dashboard strip.
class StatMetricCard extends StatelessWidget {
  const StatMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor = AppColors.primary,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);
    final textMuted = AppColors.adaptiveTextMuted(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: accentColor),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: textPrimary,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: textMuted,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
