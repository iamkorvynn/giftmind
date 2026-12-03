import 'package:material_ui/material_ui.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import 'status_badge.dart';

/// Card displaying a gift idea, price, store/link, status badge,
/// and quick Bought / Given transition actions.
class GiftIdeaCard extends StatelessWidget {
  const GiftIdeaCard({
    super.key,
    required this.gift,
    required this.currencySymbol,
    this.personName,
    this.occasionTitle,
    this.onTap,
    this.onAdvanceStatus,
    this.onDelete,
  });

  final GiftIdea gift;
  final String currencySymbol;
  final String? personName;
  final String? occasionTitle;
  final VoidCallback? onTap;
  final VoidCallback? onAdvanceStatus;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final priceText = gift.hasPrice
        ? CurrencyUtils.format(gift.estimatedPrice, symbol: currencySymbol)
        : 'No price';
    final nextStatus = gift.status.nextStatus;
    final nextActionLabel = switch (nextStatus) {
      GiftStatus.bought => 'Mark Bought',
      GiftStatus.given => 'Mark Given',
      _ => null,
    };

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gift.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        if (personName != null || occasionTitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (personName != null) personName!,
                              if (occasionTitle != null) occasionTitle!,
                            ].join(' • '),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: gift.status),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    priceText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                  ),
                  if (gift.storeOrLink.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          gift.storeOrLink,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  if (gift.status == GiftStatus.given &&
                      gift.givenAtMillis != null)
                    Text(
                      'Given ${DateTimeUtils.formatFullDateFromMillis(gift.givenAtMillis!)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.tertiary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                ],
              ),
              if (gift.notes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  gift.notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
              if (nextActionLabel != null || onDelete != null) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (nextActionLabel != null && onAdvanceStatus != null)
                      OutlinedButton.icon(
                        onPressed: onAdvanceStatus,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: Icon(
                          nextStatus == GiftStatus.bought
                              ? Icons.shopping_bag_outlined
                              : Icons.check_circle_outline,
                          size: 16,
                        ),
                        label: Text(nextActionLabel),
                      ),
                    if (onDelete != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        color: AppColors.textMuted,
                        tooltip: 'Delete gift idea',
                        onPressed: onDelete,
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
