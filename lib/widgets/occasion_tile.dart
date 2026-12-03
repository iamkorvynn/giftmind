import 'package:material_ui/material_ui.dart';

import '../models/occasion_type.dart';
import '../models/upcoming_occasion_item.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';

/// Card row displaying an upcoming birthday, anniversary, or custom occasion.
class OccasionTile extends StatelessWidget {
  const OccasionTile({
    super.key,
    required this.item,
    this.onTap,
    this.trailing,
  });

  final UpcomingOccasionItem item;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor, bg) = switch (item.occasion.type) {
      OccasionType.birthday => (
          Icons.cake_outlined,
          AppColors.primaryDark,
          AppColors.primaryContainer,
        ),
      OccasionType.anniversary => (
          Icons.favorite_outline,
          AppColors.secondary,
          AppColors.secondaryContainer,
        ),
      OccasionType.custom => (
          Icons.celebration_outlined,
          AppColors.tertiary,
          AppColors.tertiaryContainer,
        ),
    };

    final dateText = DateTimeUtils.formatMonthDay(item.nextOccurrenceLocal);
    final agePart = (item.turningAge != null && item.turningAge! > 0)
        ? ' • Turning ${item.turningAge}'
        : '';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$dateText$agePart',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: item.isToday
                      ? AppColors.primary
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.countdownLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: item.isToday ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 4),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
