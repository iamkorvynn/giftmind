import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/gift_status.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/app_motion.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_metric_card.dart';

/// Displays gifting statistics, animated donut chart by status, spend by person
/// bar chart, upcoming spend forecast, and monthly breakdown.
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
        final gifts = controller.gifts;
        final people = controller.people;
        final upcoming = controller.upcomingOccasions;
        final animate = AppMotion.enabled(context);

        final ideaCount =
            gifts.where((g) => g.status == GiftStatus.idea).length;
        final boughtCount =
            gifts.where((g) => g.status == GiftStatus.bought).length;
        final givenCount =
            gifts.where((g) => g.status == GiftStatus.given).length;
        final totalIdeas = gifts.length;

        final personSpends = <({String name, String initials, double spend})>[];
        for (final person in people) {
          final summary = controller.budgetForPerson(person);
          if (summary.spent > 0) {
            personSpends.add((
              name: person.name,
              initials: person.initials,
              spend: summary.spent,
            ));
          }
        }
        personSpends.sort((a, b) => b.spend.compareTo(a.spend));
        final topPersonSpends = personSpends.take(5).toList();
        final maxSpend = topPersonSpends.isEmpty
            ? 1.0
            : math.max(1.0, topPersonSpends.first.spend);

        final forecast30 = _forecastSpend(upcoming, 30);
        final forecast90 = _forecastSpend(upcoming, 90);
        final occasions30 = upcoming.where((i) => i.daysUntil <= 30).length;
        final occasions90 = upcoming.where((i) => i.daysUntil <= 90).length;

        final textPrimary = AppColors.adaptiveTextPrimary(context);
        final textSecondary = AppColors.adaptiveTextSecondary(context);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    PhosphorIconsFill.chartBar,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('Stats'),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
            children: [
              StaggeredEntrance(
                index: 0,
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedNumberText(
                        target: stats.totalGiftsGiven.toDouble(),
                        builder: (context, val) => StatMetricCard(
                          icon: PhosphorIconsRegular.gift,
                          label: 'Total Gifts Given',
                          value: '${val.round()}',
                          accentColor: AppColors.tertiary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedNumberText(
                        target: stats.totalSpentGiven,
                        builder: (context, val) => StatMetricCard(
                          icon: PhosphorIconsRegular.wallet,
                          label: 'Total Spent (Given)',
                          value: CurrencyUtils.format(val, symbol: currency),
                          accentColor: AppColors.primary,
                          subtitle:
                              'Committed: ${CurrencyUtils.format(stats.totalCommittedSpent, symbol: currency)}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 1,
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedNumberText(
                        target: stats.totalPeopleTracked.toDouble(),
                        builder: (context, val) => StatMetricCard(
                          icon: PhosphorIconsRegular.users,
                          label: 'People Tracked',
                          value: '${val.round()}',
                          accentColor: AppColors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedNumberText(
                        target: stats.upcomingOccasions30Days.toDouble(),
                        builder: (context, val) => StatMetricCard(
                          icon: PhosphorIconsRegular.calendarCheck,
                          label: 'Upcoming (30 Days)',
                          value: '${val.round()}',
                          accentColor: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 2,
                child: AnimatedNumberText(
                  target: stats.averageGiftPrice,
                  builder: (context, val) => StatMetricCard(
                    icon: PhosphorIconsRegular.chartLineUp,
                    label: 'Average Gift Price',
                    value: CurrencyUtils.format(val, symbol: currency),
                    accentColor: AppColors.ideaBadge,
                    subtitle: stats.pricedGiftCount == 0
                        ? 'Gifts with no price entered are excluded'
                        : 'Across ${stats.pricedGiftCount} priced gift${stats.pricedGiftCount == 1 ? '' : 's'}',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StaggeredEntrance(
                index: 3,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Ideas by status',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: textPrimary,
                                  ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.adaptiveSurfaceLow(context),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$totalIdeas total',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            AnimatedDonutChart(
                              trackColor: AppColors.adaptiveSurfaceLow(context),
                              centerValue: '$totalIdeas',
                              centerLabel: 'Total',
                              slices: [
                                DonutSlice(
                                  label: 'Idea',
                                  count: ideaCount,
                                  color: AppColors.ideaBadge,
                                ),
                                DonutSlice(
                                  label: 'Bought',
                                  count: boughtCount,
                                  color: AppColors.boughtBadge,
                                ),
                                DonutSlice(
                                  label: 'Given',
                                  count: givenCount,
                                  color: AppColors.givenBadge,
                                ),
                              ],
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                children: [
                                  _DonutLegendRow(
                                    label: 'Idea',
                                    count: ideaCount,
                                    total: totalIdeas,
                                    color: AppColors.ideaBadge,
                                  ),
                                  const SizedBox(height: 10),
                                  _DonutLegendRow(
                                    label: 'Bought',
                                    count: boughtCount,
                                    total: totalIdeas,
                                    color: AppColors.boughtBadge,
                                  ),
                                  const SizedBox(height: 10),
                                  _DonutLegendRow(
                                    label: 'Given',
                                    count: givenCount,
                                    total: totalIdeas,
                                    color: AppColors.givenBadge,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (topPersonSpends.isNotEmpty) ...[
                const SizedBox(height: 14),
                StaggeredEntrance(
                  index: 4,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Spend by person',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: textPrimary,
                                    ),
                              ),
                              Text(
                                'Top recipients',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          for (var i = 0; i < topPersonSpends.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            _PersonSpendBarRow(
                              name: topPersonSpends[i].name,
                              initials: topPersonSpends[i].initials,
                              amountText: CurrencyUtils.format(
                                topPersonSpends[i].spend,
                                symbol: currency,
                              ),
                              ratio: topPersonSpends[i].spend / maxSpend,
                              barColor: i.isEven
                                  ? AppColors.primary
                                  : AppColors.secondary,
                              animate: animate,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 5,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              PhosphorIconsRegular.calendarPlus,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Upcoming spend forecast',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: textPrimary,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _ForecastTile(
                                title: 'Next 30 days',
                                amount: CurrencyUtils.format(
                                  forecast30,
                                  symbol: currency,
                                ),
                                occasionsCount: occasions30,
                                highlight: true,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ForecastTile(
                                title: 'Next 90 days',
                                amount: CurrencyUtils.format(
                                  forecast90,
                                  symbol: currency,
                                ),
                                occasionsCount: occasions90,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                title: 'Gifts Given Per Month',
                subtitle: 'Based on recorded given dates',
              ),
              const SizedBox(height: 10),
              if (stats.giftsPerMonth.isEmpty)
                const EmptyStateCard(
                  icon: PhosphorIconsRegular.chartBar,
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
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              PhosphorIconsRegular.calendarCheck,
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

  double _forecastSpend(List<dynamic> upcoming, int windowDays) {
    var total = 0.0;
    final gifts = controller.gifts;
    final seenGiftIds = <int?>{};
    for (final item in upcoming) {
      if (item.daysUntil > windowDays) continue;
      final occId = item.occasion.id;
      final personId = item.occasion.personId;
      for (final g in gifts) {
        if (g.status == GiftStatus.given) continue;
        final matchesOccasion = occId != null && g.occasionId == occId;
        final matchesPersonGeneral =
            g.occasionId == null && personId != null && g.personId == personId;
        if ((matchesOccasion || matchesPersonGeneral) &&
            seenGiftIds.add(g.id)) {
          total += g.estimatedPrice;
        }
      }
    }
    return total;
  }
}

class _DonutLegendRow extends StatelessWidget {
  const _DonutLegendRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? ((count / total) * 100).round() : 0;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
          ),
        ),
        Text(
          '$count',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
        ),
        const SizedBox(width: 4),
        Text(
          '($pct%)',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.adaptiveTextSecondary(context),
          ),
        ),
      ],
    );
  }
}

class _PersonSpendBarRow extends StatelessWidget {
  const _PersonSpendBarRow({
    required this.name,
    required this.initials,
    required this.amountText,
    required this.ratio,
    required this.barColor,
    required this.animate,
  });

  final String name;
  final String initials;
  final String amountText;
  final double ratio;
  final Color barColor;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppColors.avatarTintFor(name);
    return Row(
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: bg,
          child: Text(
            initials,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  Text(
                    amountText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: animate ? 0 : ratio.clamp(0.0, 1.0),
                  end: ratio.clamp(0.0, 1.0),
                ),
                duration: animate ? AppMotion.chart : Duration.zero,
                curve: AppMotion.easeOut,
                builder: (context, val, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 7,
                      backgroundColor: AppColors.adaptiveSurfaceLow(context),
                      color: barColor,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ForecastTile extends StatelessWidget {
  const _ForecastTile({
    required this.title,
    required this.amount,
    required this.occasionsCount,
    this.highlight = false,
  });

  final String title;
  final String amount;
  final int occasionsCount;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.adaptiveSurfaceLow(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.adaptiveBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.adaptiveTextSecondary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: highlight
                  ? AppColors.primary
                  : AppColors.adaptiveTextPrimary(context),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                PhosphorIconsRegular.confetti,
                size: 13,
                color: AppColors.adaptiveTextSecondary(context),
              ),
              const SizedBox(width: 4),
              Text(
                '$occasionsCount ${occasionsCount == 1 ? 'occasion' : 'occasions'}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.adaptiveTextSecondary(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
