import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../models/upcoming_occasion_item.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../widgets/app_motion.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/gift_idea_card.dart';
import '../widgets/occasion_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_metric_card.dart';
import '../widgets/who_is_next_banner.dart';
import 'gift_idea_form_screen.dart';
import 'global_search_screen.dart';
import 'occasion_form_screen.dart';
import 'person_detail_screen.dart';
import 'person_form_screen.dart';
import 'settings_screen.dart';

/// Home dashboard showing the next birthday countdown hero, quick metrics,
/// actionable Ideas to Buy with 3-step trackers, and 7/30-day upcoming items.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int>? onNavigateTab;

  void _openItem(BuildContext context, UpcomingOccasionItem item) {
    if (item.person != null) {
      Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (_) => PersonDetailScreen(
            controller: controller,
            personId: item.person!.id!,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => OccasionFormScreen(
          controller: controller,
          existingOccasion: item.occasion,
        ),
      ),
    );
  }

  Future<void> _selectGiftStatus(GiftIdea gift, GiftStatus target) async {
    if (gift.status == target) return;
    final givenAt = target == GiftStatus.given
        ? (gift.givenAtMillis ??
            DateTimeUtils.utcMillisFromLocalDate(
              DateTimeUtils.dateOnlyLocal(DateTime.now()),
            ))
        : null;
    await controller.updateGiftIdea(
      gift.copyWith(
        status: target,
        givenAtMillis: givenAt,
        clearGivenAt: target != GiftStatus.given,
      ),
    );
  }

  void _openQuickAddIdea(BuildContext context) {
    final people = controller.people;
    if (people.isEmpty) return;
    Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => GiftIdeaFormScreen(
          controller: controller,
          personId: people.first.id!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final upcomingAll = controller.upcomingOccasions;
        final nextItem = upcomingAll.isNotEmpty ? upcomingAll.first : null;
        final next7 = upcomingAll.where((i) => i.isWithin7Days).toList();
        final next30 = upcomingAll.where((i) => i.isWithin30Days).toList();
        final activeIdeas = controller.gifts
            .where((g) => g.status != GiftStatus.given)
            .take(5)
            .toList();
        final stats = controller.stats;
        final currency = controller.settings.currencySymbol;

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
                    PhosphorIconsFill.gift,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('GiftMind'),
              ],
            ),
            actions: [
              IconButton(
                key: const ValueKey('dashboard_search_button'),
                tooltip: 'Search people and gifts',
                icon: const Icon(PhosphorIconsRegular.magnifyingGlass),
                onPressed: () {
                  Navigator.of(context).push(
                    AppPageRoute<void>(
                      builder: (_) => GlobalSearchScreen(controller: controller),
                    ),
                  );
                },
              ),
              IconButton(
                key: const ValueKey('dashboard_settings_button'),
                tooltip: 'Settings',
                icon: const Icon(PhosphorIconsRegular.gearSix),
                onPressed: () {
                  if (onNavigateTab != null) {
                    onNavigateTab!(4);
                  } else {
                    Navigator.of(context).push(
                      AppPageRoute<void>(
                        builder: (_) => SettingsScreen(controller: controller),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('dashboard_add_person_fab'),
            heroTag: 'dashboard_add_person_fab',
            onPressed: () {
              Navigator.of(context).push(
                AppPageRoute<bool>(
                  builder: (_) => PersonFormScreen(controller: controller),
                ),
              );
            },
            icon: const Icon(PhosphorIconsRegular.userPlus, size: 20),
            label: const Text('Add Person'),
          ),
          body: controller.isLoading && !controller.initialized
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: const [
                    SkeletonCardPlaceholder(height: 118),
                    SizedBox(height: 14),
                    SkeletonCardPlaceholder(height: 96),
                    SizedBox(height: 14),
                    SkeletonCardPlaceholder(height: 140),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 104),
                  children: [
                    StaggeredEntrance(
                      index: 0,
                      child: WhoIsNextBanner(
                        nextItem: nextItem,
                        onTap: nextItem != null
                            ? () => _openItem(context, nextItem)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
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
                                accentColor: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AnimatedNumberText(
                              target: stats.upcomingOccasions30Days.toDouble(),
                              builder: (context, val) => StatMetricCard(
                                icon: PhosphorIconsRegular.calendarCheck,
                                label: 'Next 30 Days',
                                value: '${val.round()}',
                                accentColor: AppColors.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AnimatedNumberText(
                              target: stats.totalSpentGiven,
                              builder: (context, val) => StatMetricCard(
                                icon: PhosphorIconsRegular.gift,
                                label: 'Total Spent',
                                value: CurrencyUtils.format(
                                  val,
                                  symbol: currency,
                                ),
                                accentColor: AppColors.tertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (activeIdeas.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      SectionHeader(
                        title: 'Ideas to buy',
                        subtitle:
                            '${activeIdeas.length} active gift${activeIdeas.length == 1 ? '' : 's'} in progress',
                        actionLabel:
                            controller.people.isNotEmpty ? '+ Add idea' : null,
                        onAction: controller.people.isNotEmpty
                            ? () => _openQuickAddIdea(context)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      for (var i = 0; i < activeIdeas.length; i++) ...[
                        StaggeredEntrance(
                          index: i + 2,
                          child: GiftIdeaCard(
                            gift: activeIdeas[i],
                            currencySymbol: currency,
                            personName: controller
                                .personById(activeIdeas[i].personId)
                                ?.name,
                            occasionTitle: controller
                                .occasionById(activeIdeas[i].occasionId)
                                ?.title,
                            onTap: () {
                              Navigator.of(context).push(
                                AppPageRoute<bool>(
                                  builder: (_) => GiftIdeaFormScreen(
                                    controller: controller,
                                    personId: activeIdeas[i].personId,
                                    existingGift: activeIdeas[i],
                                  ),
                                ),
                              );
                            },
                            onSelectStatus: (status) =>
                                _selectGiftStatus(activeIdeas[i], status),
                            onAdvanceStatus: () =>
                                controller.advanceGiftStatus(activeIdeas[i]),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                    const SizedBox(height: 18),
                    SectionHeader(
                      title: 'Next 7 Days',
                      subtitle: next7.isEmpty
                          ? 'No occasions in the next week'
                          : '${next7.length} celebration${next7.length == 1 ? '' : 's'} soon',
                      actionLabel: onNavigateTab != null ? 'Upcoming' : null,
                      onAction: onNavigateTab != null
                          ? () => onNavigateTab!(2)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    if (next7.isEmpty)
                      StaggeredEntrance(
                        index: 2,
                        child: EmptyStateCard(
                          icon: PhosphorIconsRegular.confetti,
                          title: upcomingAll.isEmpty
                              ? 'Your gift planner is empty'
                              : 'Nothing in the next 7 days',
                          subtitle: upcomingAll.isEmpty
                              ? 'Add your first person or special occasion to start tracking birthdays, gift ideas, and budgets.'
                              : 'Check the next 30 days below or add a new occasion.',
                          actionLabel:
                              upcomingAll.isEmpty ? 'Add Person' : null,
                          onAction: upcomingAll.isEmpty
                              ? () {
                                  Navigator.of(context).push(
                                    AppPageRoute<bool>(
                                      builder: (_) => PersonFormScreen(
                                          controller: controller),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      )
                    else
                      for (var i = 0; i < next7.length; i++) ...[
                        StaggeredEntrance(
                          index: i + 2,
                          child: OccasionTile(
                            item: next7[i],
                            onTap: () => _openItem(context, next7[i]),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    if (next30.length > next7.length) ...[
                      const SizedBox(height: 18),
                      SectionHeader(
                        title: 'Later in Next 30 Days',
                        actionLabel: onNavigateTab != null ? 'See all' : null,
                        onAction: onNavigateTab != null
                            ? () => onNavigateTab!(2)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      for (final item
                          in next30.where((i) => !i.isWithin7Days)) ...[
                        OccasionTile(
                          item: item,
                          onTap: () => _openItem(context, item),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ],
                ),
        );
      },
    );
  }
}
