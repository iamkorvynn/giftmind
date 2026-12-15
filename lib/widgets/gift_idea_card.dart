import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import 'app_motion.dart';
import 'status_badge.dart';

/// Card displaying a gift idea, price, store/link, notes, and an interactive
/// 3-step Idea -> Bought -> Given status journey tracker.
class GiftIdeaCard extends StatelessWidget {
  const GiftIdeaCard({
    super.key,
    required this.gift,
    required this.currencySymbol,
    this.personName,
    this.occasionTitle,
    this.onTap,
    this.onAdvanceStatus,
    this.onSelectStatus,
    this.onDelete,
  });

  final GiftIdea gift;
  final String currencySymbol;
  final String? personName;
  final String? occasionTitle;
  final VoidCallback? onTap;
  final VoidCallback? onAdvanceStatus;
  final ValueChanged<GiftStatus>? onSelectStatus;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final priceText = gift.hasPrice
        ? CurrencyUtils.format(gift.estimatedPrice, symbol: currencySymbol)
        : 'No price';
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);
    final textMuted = AppColors.adaptiveTextMuted(context);

    final (leadingBg, leadingFg, leadingIcon) = switch (gift.status) {
      GiftStatus.idea => (
          AppColors.ideaContainer,
          AppColors.ideaBadge,
          PhosphorIconsRegular.lightbulb,
        ),
      GiftStatus.bought => (
          AppColors.boughtContainer,
          AppColors.boughtBadge,
          PhosphorIconsRegular.shoppingBag,
        ),
      GiftStatus.given => (
          AppColors.givenContainer,
          AppColors.givenBadge,
          PhosphorIconsRegular.gift,
        ),
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: leadingBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(leadingIcon, size: 20, color: leadingFg),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gift.title,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: textPrimary,
                                  ),
                        ),
                        if (personName != null || occasionTitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            [?personName, ?occasionTitle].join(' • '),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        priceText,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: gift.hasPrice
                                  ? textPrimary
                                  : textMuted,
                            ),
                      ),
                      if (onDelete != null)
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(
                            PhosphorIconsRegular.trash,
                            size: 18,
                            color: textMuted,
                          ),
                          tooltip: 'Delete gift idea',
                          onPressed: onDelete,
                        ),
                    ],
                  ),
                ],
              ),
              if (gift.storeOrLink.isNotEmpty ||
                  (gift.status == GiftStatus.given &&
                      gift.givenAtMillis != null)) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (gift.storeOrLink.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.adaptiveSurfaceLow(context),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIconsRegular.storefront,
                              size: 13,
                              color: textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              gift.storeOrLink,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    if (gift.status == GiftStatus.given &&
                        gift.givenAtMillis != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.givenContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              PhosphorIconsFill.checkCircle,
                              size: 13,
                              color: AppColors.givenBadge,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Given ${DateTimeUtils.formatFullDateFromMillis(gift.givenAtMillis!)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppColors.givenBadge,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              if (gift.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  gift.notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: textSecondary,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: AppMotion.enabled(context)
                    ? AppMotion.micro
                    : Duration.zero,
                child: GiftStatusJourneyTracker(
                  key: ValueKey('${gift.id}_${gift.status.name}'),
                  currentStatus: gift.status,
                  onSelectStatus: onSelectStatus,
                  onAdvanceStatus: onAdvanceStatus,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
