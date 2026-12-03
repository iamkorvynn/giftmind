import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../models/person.dart';
import '../models/upcoming_occasion_item.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import 'relationship_chip.dart';

/// Card displaying a person's avatar, relationship, birthday countdown,
/// and gift budget status.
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
    final countdown = nextBirthday != null
        ? ' • ${nextBirthday!.countdownLabel}'
        : '';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primaryContainer,
                child: Text(
                  person.initials,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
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
                        Expanded(
                          child: Text(
                            person.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                          ),
                        ),
                        RelationshipChip(label: person.relationship),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Birthday: $birthText$countdown',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${budgetSummary.totalGifts} gift${budgetSummary.totalGifts == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (budgetSummary.hasBudget) ...[
                          const Text(' • '),
                          Text(
                            budgetSummary.isOverBudget
                                ? 'Over by ${CurrencyUtils.format(budgetSummary.overBy, symbol: currencySymbol)}'
                                : '${CurrencyUtils.format(budgetSummary.spent, symbol: currencySymbol)} / ${CurrencyUtils.format(budgetSummary.planned, symbol: currencySymbol)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: budgetSummary.isOverBudget
                                      ? AppColors.warning
                                      : AppColors.tertiary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.textMuted,
                  tooltip: 'Delete person',
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
