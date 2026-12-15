import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/occasion_type.dart';
import '../models/upcoming_occasion_item.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import '../widgets/app_motion.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/month_calendar_card.dart';
import '../widgets/occasion_tile.dart';
import '../widgets/section_header.dart';
import 'occasion_form_screen.dart';
import 'person_detail_screen.dart';

/// Upcoming celebrations sorted soonest first (Next 7 / 30 days / Later),
/// with occasion type filtering and animated list/calendar cross-fade.
class UpcomingScreen extends StatefulWidget {
  const UpcomingScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<UpcomingScreen> createState() => _UpcomingScreenState();
}

class _UpcomingScreenState extends State<UpcomingScreen> {
  bool _showCalendar = false;
  late DateTime _focusedMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
  }

  Future<void> _openAddOccasion() async {
    await Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => OccasionFormScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _handleOccasionTap(UpcomingOccasionItem item) async {
    if (item.person != null && item.occasion.isAutoBirthday) {
      await Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (_) => PersonDetailScreen(
            controller: widget.controller,
            personId: item.person!.id!,
          ),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => OccasionFormScreen(
          controller: widget.controller,
          existingOccasion: item.occasion,
        ),
      ),
    );
  }

  Future<void> _deleteOccasion(UpcomingOccasionItem item) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete occasion?',
      message: 'Remove "${item.displayTitle}"?',
    );
    if (confirmed && item.occasion.id != null) {
      await widget.controller.deleteOccasion(item.occasion.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allFiltered = widget.controller.filteredUpcomingOccasions;
        final next7 = allFiltered.where((i) => i.isWithin7Days).toList();
        final next8To30 = allFiltered
            .where((i) => !i.isWithin7Days && i.isWithin30Days)
            .toList();
        final later = allFiltered.where((i) => !i.isWithin30Days).toList();
        final selectedType = widget.controller.upcomingTypeFilter;
        final animate = AppMotion.enabled(context);

        final monthMatches = _selectedDate == null
            ? allFiltered.where((i) {
                final resolved = DateTimeUtils.resolveYearlyDate(
                  _focusedMonth.year,
                  i.nextOccurrenceLocal.month,
                  i.nextOccurrenceLocal.day,
                );
                return resolved.month == _focusedMonth.month;
              }).toList()
            : allFiltered.where((i) {
                final resolved = DateTimeUtils.resolveYearlyDate(
                  _focusedMonth.year,
                  i.nextOccurrenceLocal.month,
                  i.nextOccurrenceLocal.day,
                );
                return resolved.month == _selectedDate!.month &&
                    resolved.day == _selectedDate!.day;
              }).toList();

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
                    PhosphorIconsFill.calendarHeart,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('Upcoming'),
              ],
            ),
            actions: [
              IconButton(
                key: const ValueKey('toggle_calendar_button'),
                tooltip: _showCalendar ? 'List view' : 'Calendar view',
                icon: Icon(
                  _showCalendar
                      ? PhosphorIconsRegular.listBullets
                      : PhosphorIconsRegular.calendar,
                ),
                onPressed: () {
                  setState(() => _showCalendar = !_showCalendar);
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('add_occasion_fab'),
            heroTag: 'upcoming_add_occasion_fab',
            onPressed: _openAddOccasion,
            icon: const Icon(PhosphorIconsRegular.calendarPlus, size: 20),
            label: const Text('Add Occasion'),
          ),
          body: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: selectedType == null,
                      onSelected: (_) =>
                          widget.controller.setUpcomingTypeFilter(null),
                    ),
                    const SizedBox(width: 8),
                    for (final type in OccasionType.values) ...[
                      FilterChip(
                        label: Text(type.label),
                        selected: selectedType == type,
                        onSelected: (_) =>
                            widget.controller.setUpcomingTypeFilter(
                          selectedType == type ? null : type,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: animate ? AppMotion.transition : Duration.zero,
                  switchInCurve: AppMotion.easeOut,
                  child: ListView(
                    key: ValueKey(_showCalendar),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
                    children: [
                      if (_showCalendar) ...[
                        MonthCalendarCard(
                          focusedMonth: _focusedMonth,
                          selectedDate: _selectedDate,
                          occasions: allFiltered,
                          onPreviousMonth: () {
                            setState(() {
                              _focusedMonth = DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month - 1,
                              );
                              _selectedDate = null;
                            });
                          },
                          onNextMonth: () {
                            setState(() {
                              _focusedMonth = DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month + 1,
                              );
                              _selectedDate = null;
                            });
                          },
                          onSelectDate: (date) {
                            setState(() {
                              if (_selectedDate == date) {
                                _selectedDate = null;
                              } else {
                                _selectedDate = date;
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        SectionHeader(
                          title: _selectedDate != null
                              ? 'On ${DateTimeUtils.formatMonthDay(_selectedDate!)}'
                              : 'In ${DateTimeUtils.formatMonthYear(_focusedMonth.year, _focusedMonth.month)}',
                          actionLabel:
                              _selectedDate != null ? 'Show month' : null,
                          onAction: _selectedDate != null
                              ? () => setState(() => _selectedDate = null)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        if (monthMatches.isEmpty)
                          const EmptyStateCard(
                            icon: PhosphorIconsRegular.calendarX,
                            title: 'No occasions on this date',
                            subtitle:
                                'Select a highlighted day or tap Add Occasion.',
                          )
                        else
                          for (var i = 0; i < monthMatches.length; i++) ...[
                            StaggeredEntrance(
                              index: i,
                              child: _buildTile(monthMatches[i]),
                            ),
                            const SizedBox(height: 8),
                          ],
                      ] else if (allFiltered.isEmpty) ...[
                        StaggeredEntrance(
                          child: EmptyStateCard(
                            icon: PhosphorIconsRegular.confetti,
                            title: 'No upcoming occasions',
                            subtitle:
                                'Add people with birthdays or create custom anniversaries and events.',
                            actionLabel: 'Add Occasion',
                            onAction: _openAddOccasion,
                          ),
                        ),
                      ] else ...[
                        if (next7.isNotEmpty) ...[
                          _TimelineHeader(
                            title: 'Next 7 Days',
                            count: next7.length,
                            highlight: true,
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < next7.length; i++) ...[
                            StaggeredEntrance(
                              index: i,
                              child: _buildTile(next7[i]),
                            ),
                            const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 12),
                        ],
                        if (next8To30.isNotEmpty) ...[
                          _TimelineHeader(
                            title: 'Next 30 Days',
                            count: next8To30.length,
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < next8To30.length; i++) ...[
                            StaggeredEntrance(
                              index: i,
                              child: _buildTile(next8To30[i]),
                            ),
                            const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 12),
                        ],
                        if (later.isNotEmpty) ...[
                          _TimelineHeader(
                            title: 'Later This Year',
                            count: later.length,
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < later.length; i++) ...[
                            StaggeredEntrance(
                              index: i,
                              child: _buildTile(later[i]),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTile(UpcomingOccasionItem item) {
    return OccasionTile(
      item: item,
      onTap: () => _handleOccasionTap(item),
      trailing: item.occasion.isAutoBirthday
          ? null
          : IconButton(
              icon: const Icon(PhosphorIconsRegular.trash, size: 18),
              tooltip: 'Delete occasion',
              onPressed: () => _deleteOccasion(item),
            ),
    );
  }
}

class _TimelineHeader extends StatelessWidget {
  const _TimelineHeader({
    required this.title,
    required this.count,
    this.highlight = false,
  });

  final String title;
  final int count;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: textPrimary,
              ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: highlight
                ? AppColors.primaryContainer
                : AppColors.adaptiveSurfaceLow(context),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count ${count == 1 ? 'occasion' : 'occasions'}',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primaryDark : textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
