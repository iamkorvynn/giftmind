import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_metric_card.dart';

/// Displays dynamically computed gifting statistics and monthly breakdown.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final stats = controller.stats;
        final currency = controller.settings.currencySymbol;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Stats'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatMetricCard(
                      icon: Icons.card_giftcard,
                      label: 'Total Gifts Given',
                      value: '${stats.totalGiftsGiven}',
                      accentColor: AppColors.tertiary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatMetricCard(
                      icon: Icons.payments_outlined,
                      label: 'Total Spent (Given)',
                      value: CurrencyUtils.format(
                        stats.totalSpentGiven,
                        symbol: currency,
                      ),
                      accentColor: AppColors.primary,
                      subtitle:
                          'Committed: ${CurrencyUtils.format(stats.totalCommittedSpent, symbol: currency)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatMetricCard(
                      icon: Icons.people_outline,
                      label: 'People Tracked',
                      value: '${stats.totalPeopleTracked}',
                      accentColor: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatMetricCard(
                      icon: Icons.event_available_outlined,
                      label: 'Upcoming (30 Days)',
                      value: '${stats.upcomingOccasions30Days}',
                      accentColor: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StatMetricCard(
                icon: Icons.analytics_outlined,
                label: 'Average Gift Price',
                value: CurrencyUtils.format(
                  stats.averageGiftPrice,
                  symbol: currency,
                ),
                accentColor: AppColors.ideaBadge,
                subtitle: stats.pricedGiftCount == 0
                    ? 'Gifts with no price entered are excluded'
                    : 'Across ${stats.pricedGiftCount} priced gift${stats.pricedGiftCount == 1 ? '' : 's'}',
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Gifts Given Per Month',
                subtitle: 'Based on recorded given dates',
              ),
              const SizedBox(height: 10),
              if (stats.giftsPerMonth.isEmpty)
                const EmptyStateCard(
                  icon: Icons.bar_chart_outlined,
                  title: 'No gifts given yet',
                  subtitle:
                      'When you mark a gift as Given, monthly gift counts and spending appear here.',
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < stats.giftsPerMonth.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: AppColors.tertiary,
                            ),
                          ),
                          title: Text(
                            DateTimeUtils.formatMonthYear(
                              stats.giftsPerMonth[i].year,
                              stats.giftsPerMonth[i].month,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${stats.giftsPerMonth[i].giftCount} gift${stats.giftsPerMonth[i].giftCount == 1 ? '' : 's'} given',
                          ),
                          trailing: Text(
                            CurrencyUtils.format(
                              stats.giftsPerMonth[i].totalSpent,
                              symbol: currency,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
