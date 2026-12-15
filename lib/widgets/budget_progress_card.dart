import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import 'app_motion.dart';

/// Displays planned vs spent gift budget with animated dual-tone progress bar
/// and over-budget warning banner when exceeded.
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
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);
    final percentUsed = summary.hasBudget && summary.planned > 0
        ? ((summary.spent / summary.planned) * 100).round()
        : 0;
    final animate = AppMotion.enabled(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    PhosphorIconsRegular.wallet,
                    size: 18,
                    color: AppColors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                  ),
                ),
                if (summary.hasBudget)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: summary.isOverBudget
                          ? AppColors.warningContainer
                          : AppColors.adaptiveSurfaceLow(context),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$percentUsed% used',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: summary.isOverBudget
                            ? AppColors.warning
                            : textSecondary,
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
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Spent: $spentText',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                ),
                Text(
                  summary.hasBudget
                      ? 'Planned: $plannedText'
                      : 'No budget set',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            if (summary.hasBudget) ...[
              const SizedBox(height: 10),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: animate ? 0 : summary.progressRatio,
                  end: summary.progressRatio,
                ),
                duration: animate ? AppMotion.chart : Duration.zero,
                curve: AppMotion.easeOut,
                builder: (context, ratio, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                      backgroundColor: AppColors.adaptiveSurfaceLow(context),
                      color: summary.isOverBudget
                          ? AppColors.warning
                          : AppColors.primary,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              if (summary.isOverBudget)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        PhosphorIconsFill.warning,
                        size: 17,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 7),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${summary.boughtCount} bought • ${summary.ideaCount} ideas',
                      style: TextStyle(
                        color: textSecondary,
                        fontWeight: FontWeight.w500,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      'Remaining: $remainingText',
                      style: const TextStyle(
                        color: AppColors.tertiary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
