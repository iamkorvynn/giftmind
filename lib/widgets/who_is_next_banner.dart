import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/occasion_type.dart';
import '../models/upcoming_occasion_item.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import 'app_motion.dart';

/// Celebratory hero banner highlighting the soonest upcoming person/occasion,
/// matching the Stitch Dashboard countdown card.
class WhoIsNextBanner extends StatelessWidget {
  const WhoIsNextBanner({
    super.key,
    required this.nextItem,
    this.onTap,
  });

  final UpcomingOccasionItem? nextItem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final surface = AppColors.adaptiveSurface(context);
    final borderColor = AppColors.adaptiveBorder(context);
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);

    if (nextItem == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.darkPrimaryContainer, AppColors.darkSurfaceVariant]
                : [AppColors.primaryContainer, AppColors.secondaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: surface.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                PhosphorIconsFill.gift,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ready to plan thoughtful gifts',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add a person or occasion to see who is celebrating next.',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final item = nextItem!;
    final dateText = DateTimeUtils.formatFullDate(item.nextOccurrenceLocal);
    final hasAge = item.turningAge != null && item.turningAge! > 0;
    final initials = item.person?.initials ?? item.occasion.title.substring(0, 1).toUpperCase();
    final occasionIcon = switch (item.occasion.type) {
      OccasionType.birthday => PhosphorIconsFill.cake,
      OccasionType.anniversary => PhosphorIconsFill.heart,
      OccasionType.custom => PhosphorIconsFill.confetti,
    };

    return ScaleTap(
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [AppColors.darkSurface, AppColors.darkPrimaryContainer.withValues(alpha: 0.55)]
                    : [Colors.white, AppColors.primaryContainer.withValues(alpha: 0.45)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CelebratoryConfettiDots(
                    colors: [
                      AppColors.primary,
                      AppColors.secondary,
                      AppColors.tertiary,
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryContainer,
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.28),
                                width: 2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initials,
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: surface, width: 2),
                              ),
                              child: Icon(
                                occasionIcon,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'WHO IS NEXT',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.displayTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (hasAge)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondaryContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Turning ${item.turningAge}',
                                      style: const TextStyle(
                                        color: AppColors.onSecondaryContainer,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                Text(
                                  dateText,
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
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
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: item.isToday
                              ? AppColors.primary
                              : AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIconsFill.confetti,
                              size: 14,
                              color: item.isToday
                                  ? Colors.white
                                  : AppColors.primaryDark,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              item.countdownLabel,
                              style: TextStyle(
                                color: item.isToday
                                    ? Colors.white
                                    : AppColors.primaryDark,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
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
  }
}
