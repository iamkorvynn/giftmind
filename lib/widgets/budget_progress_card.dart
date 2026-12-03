import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';

/// Displays planned vs spent gift budget with remaining amount and
/// an over-budget warning banner when exceeded.
class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.title,
    required this.summary,
    required this.currencySymbol,
    this.onEditBudget,
  });

  final String title;
  final BudgetSummary summary;
  final String currencySymbol;
  final VoidCallback? onEditBudget;

  @override
  Widget build(BuildContext context) {
    final spentText = CurrencyUtils.format(summary.spent, symbol: currencySymbol);
    final plannedText =
        CurrencyUtils.format(summary.planned, symbol: currencySymbol);
    final remainingText = CurrencyUtils.format(
      summary.remaining.abs(),
      symbol: currencySymbol,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                  ),
                ),
                if (onEditBudget != null)
                  TextButton(
                    onPressed: onEditBudget,
                    child: Text(summary.hasBudget ? 'Edit' : 'Set budget'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Spent: $spentText',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  summary.hasBudget
                      ? 'Planned: $plannedText'
                      : 'No budget set',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
            if (summary.hasBudget) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: summary.progressRatio,
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceVariant,
                  color: summary.isOverBudget
                      ? AppColors.warning
                      : AppColors.tertiary,
                ),
              ),
              const SizedBox(height: 10),
              if (summary.isOverBudget)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Over budget by $remainingText',
                          style: const TextStyle(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Text(
                  'Remaining: $remainingText',
                  style: const TextStyle(
                    color: AppColors.tertiary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
