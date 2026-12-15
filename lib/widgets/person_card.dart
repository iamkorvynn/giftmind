import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/budget_summary.dart';
import '../models/person.dart';
import '../models/upcoming_occasion_item.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import 'relationship_chip.dart';

/// Card displaying a person's avatar, relationship pill, birthday countdown
/// pill, and gift budget status matching the Stitch People List design.
class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.person,
    required this.budgetSummary,
    required this.currencySymbol,
    this.nextBirthday,
    this.onTap,
    this.onDelete,
  });

  final Person person;
  final BudgetSummary budgetSummary;
  final String currencySymbol;
  final UpcomingOccasionItem? nextBirthday;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final birthText = DateTimeUtils.formatMonthDay(
      DateTimeUtils.localDateFromUtcMillis(person.birthdayMillis),
    );
    final turningAge = nextBirthday?.turningAge;
    final ageSuffix = (turningAge != null && turningAge > 0)
        ? ' • Turning $turningAge'
        : '';
    final (avatarBg, avatarFg) = AppColors.avatarTintFor(person.name);
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);
    final textMuted = AppColors.adaptiveTextMuted(context);

    final isSoon = nextBirthday != null && nextBirthday!.daysUntil <= 14;
    final pillBg = nextBirthday == null
        ? AppColors.adaptiveSurfaceLow(context)
        : nextBirthday!.isToday
            ? AppColors.primary
            : isSoon
                ? AppColors.primaryContainer
                : AppColors.secondaryContainer;
    final pillFg = nextBirthday == null
        ? textSecondary
        : nextBirthday!.isToday
            ? Colors.white
            : isSoon
                ? AppColors.onPrimaryContainer
                : AppColors.onSecondaryContainer;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Hero(
                tag: 'person_avatar_${person.id ?? person.name}',
                child: CircleAvatar(
                  radius: 25,
                  backgroundColor: avatarBg,
                  child: Text(
                    person.initials,
                    style: TextStyle(
                      color: avatarFg,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RelationshipChip(label: person.relationship),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$birthText$ageSuffix',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${budgetSummary.totalGifts} gift${budgetSummary.totalGifts == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (budgetSummary.hasBudget) ...[
                          Text(' • ', style: TextStyle(color: textMuted)),
                          Flexible(
                            child: Text(
                              budgetSummary.isOverBudget
                                  ? 'Over by ${CurrencyUtils.format(budgetSummary.overBy, symbol: currencySymbol)}'
                                  : '${CurrencyUtils.format(budgetSummary.spent, symbol: currencySymbol)} / ${CurrencyUtils.format(budgetSummary.planned, symbol: currencySymbol)}',
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: budgetSummary.isOverBudget
                                        ? AppColors.warning
                                        : AppColors.tertiary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (nextBirthday != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        nextBirthday!.countdownLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: pillFg,
                        ),
                      ),
                    ),
                  if (onDelete != null) ...[
                    const SizedBox(height: 4),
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
                      tooltip: 'Delete person',
                      onPressed: onDelete,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
