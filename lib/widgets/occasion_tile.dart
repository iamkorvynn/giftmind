import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/occasion_type.dart';
import '../models/upcoming_occasion_item.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';

/// Card row displaying an upcoming birthday, anniversary, or custom occasion,
/// matching the Stitch Upcoming timeline cards.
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
          PhosphorIconsFill.cake,
          AppColors.primaryDark,
          AppColors.primaryContainer,
        ),
      OccasionType.anniversary => (
          PhosphorIconsFill.heart,
          AppColors.secondary,
          AppColors.secondaryContainer,
        ),
      OccasionType.custom => (
          PhosphorIconsFill.confetti,
          AppColors.tertiary,
          AppColors.tertiaryContainer,
        ),
    };

    final dateText = DateTimeUtils.formatMonthDay(item.nextOccurrenceLocal);
    final hasAge = item.turningAge != null && item.turningAge! > 0;
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);
    final isSoon = item.daysUntil <= 7;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: item.person != null
                        ? Text(
                            item.person!.initials,
                            style: TextStyle(
                              color: iconColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          )
                        : Icon(icon, color: iconColor, size: 22),
                  ),
                  if (item.person != null)
                    Positioned(
                      bottom: -2,
                      right: -2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: iconColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.adaptiveSurface(context),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(icon, color: Colors.white, size: 10),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          dateText,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        if (hasAge)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.adaptiveSurfaceLow(context),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.adaptiveBorder(context),
                              ),
                            ),
                            child: Text(
                              'Turns ${item.turningAge}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: textSecondary,
                              ),
                            ),
                          ),
                      ],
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
                      : isSoon
                          ? AppColors.primaryContainer
                          : AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.countdownLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: item.isToday
                        ? Colors.white
                        : isSoon
                            ? AppColors.onPrimaryContainer
                            : AppColors.onSecondaryContainer,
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
