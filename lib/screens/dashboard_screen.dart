import 'package:material_ui/material_ui.dart';

import '../models/upcoming_occasion_item.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/occasion_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_metric_card.dart';
import '../widgets/who_is_next_banner.dart';
import 'global_search_screen.dart';
import 'occasion_form_screen.dart';
import 'person_detail_screen.dart';
import 'person_form_screen.dart';

/// Home dashboard showing Who Is Next, quick stats, and 7/30-day upcoming items.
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
        MaterialPageRoute<void>(
          builder: (_) => PersonDetailScreen(
            controller: controller,
            personId: item.person!.id!,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => OccasionFormScreen(
          controller: controller,
          existingOccasion: item.occasion,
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
        final stats = controller.stats;
        final currency = controller.settings.currencySymbol;

        return Scaffold(
          appBar: AppBar(
            title: const Text('GiftMind'),
            actions: [
              IconButton(
                key: const ValueKey('dashboard_search_button'),
                tooltip: 'Search people and gifts',
                icon: const Icon(Icons.search),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GlobalSearchScreen(controller: controller),
                    ),
                  );
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('dashboard_add_person_fab'),
            heroTag: 'dashboard_add_person_fab',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => PersonFormScreen(controller: controller),
                ),
              );
            },
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Person'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              WhoIsNextBanner(
                nextItem: nextItem,
                onTap: nextItem != null
                    ? () => _openItem(context, nextItem)
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StatMetricCard(
                      icon: Icons.people_outline,
                      label: 'People Tracked',
                      value: '${stats.totalPeopleTracked}',
                      accentColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatMetricCard(
                      icon: Icons.event_outlined,
                      label: 'Next 30 Days',
                      value: '${stats.upcomingOccasions30Days}',
                      accentColor: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatMetricCard(
                      icon: Icons.card_giftcard,
                      label: 'Total Spent',
                      value: CurrencyUtils.format(
                        stats.totalSpentGiven,
                        symbol: currency,
                      ),
                      accentColor: AppColors.tertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Next 7 Days',
                subtitle: next7.isEmpty
                    ? 'No occasions in the next week'
                    : '${next7.length} celebration${next7.length == 1 ? '' : 's'} soon',
                actionLabel: onNavigateTab != null ? 'Upcoming' : null,
                onAction:
                    onNavigateTab != null ? () => onNavigateTab!(2) : null,
              ),
              const SizedBox(height: 8),
              if (next7.isEmpty)
                EmptyStateCard(
                  icon: Icons.celebration_outlined,
                  title: upcomingAll.isEmpty
                      ? 'Your gift planner is empty'
                      : 'Nothing in the next 7 days',
                  subtitle: upcomingAll.isEmpty
                      ? 'Add your first person or special occasion to start tracking birthdays, gift ideas, and budgets.'
                      : 'Check the next 30 days below or add a new occasion.',
                  actionLabel: upcomingAll.isEmpty ? 'Add Person' : null,
                  onAction: upcomingAll.isEmpty
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute<bool>(
                              builder: (_) =>
                                  PersonFormScreen(controller: controller),
                            ),
                          );
                        }
                      : null,
                )
              else
                for (final item in next7) ...[
                  OccasionTile(
                    item: item,
                    onTap: () => _openItem(context, item),
                  ),
                  const SizedBox(height: 8),
                ],
              if (next30.length > next7.length) ...[
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Later in Next 30 Days',
                  actionLabel: onNavigateTab != null ? 'See all' : null,
                  onAction:
                      onNavigateTab != null ? () => onNavigateTab!(2) : null,
                ),
                const SizedBox(height: 8),
                for (final item in next30.where((i) => !i.isWithin7Days)) ...[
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
