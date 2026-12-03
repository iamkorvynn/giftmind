import 'package:material_ui/material_ui.dart';

import '../models/occasion_type.dart';
import '../models/upcoming_occasion_item.dart';
import '../state/app_controller.dart';
import '../utils/date_time_utils.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/month_calendar_card.dart';
import '../widgets/occasion_tile.dart';
import '../widgets/section_header.dart';
import 'occasion_form_screen.dart';
import 'person_detail_screen.dart';

/// Upcoming celebrations sorted soonest first (Next 7 / 30 days / Later),
/// with occasion type filtering and a toggleable monthly calendar view.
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
      MaterialPageRoute<bool>(
        builder: (_) => OccasionFormScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _handleOccasionTap(UpcomingOccasionItem item) async {
    if (item.person != null && item.occasion.isAutoBirthday) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PersonDetailScreen(
            controller: widget.controller,
            personId: item.person!.id!,
          ),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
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
            title: const Text('Upcoming'),
            actions: [
              IconButton(
                key: const ValueKey('toggle_calendar_button'),
                tooltip: _showCalendar ? 'List view' : 'Calendar view',
                icon: Icon(
                  _showCalendar
                      ? Icons.view_agenda_outlined
                      : Icons.calendar_month_outlined,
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
            icon: const Icon(Icons.event_available),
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
                        onSelected: (_) => widget.controller
                            .setUpcomingTypeFilter(
                          selectedType == type ? null : type,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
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
                          icon: Icons.event_busy_outlined,
                          title: 'No occasions on this date',
                          subtitle:
                              'Select a highlighted day or tap Add Occasion.',
                        )
                      else
                        for (final item in monthMatches) ...[
                          _buildTile(item),
                          const SizedBox(height: 8),
                        ],
                    ] else if (allFiltered.isEmpty) ...[
                      EmptyStateCard(
                        icon: Icons.celebration_outlined,
                        title: 'No upcoming occasions',
                        subtitle:
                            'Add people with birthdays or create custom anniversaries and events.',
                        actionLabel: 'Add Occasion',
                        onAction: _openAddOccasion,
                      ),
                    ] else ...[
                      if (next7.isNotEmpty) ...[
                        const SectionHeader(title: 'Next 7 Days'),
                        const SizedBox(height: 8),
                        for (final item in next7) ...[
                          _buildTile(item),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (next8To30.isNotEmpty) ...[
                        const SectionHeader(title: 'Next 30 Days'),
                        const SizedBox(height: 8),
                        for (final item in next8To30) ...[
                          _buildTile(item),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (later.isNotEmpty) ...[
                        const SectionHeader(title: 'Later This Year'),
                        const SizedBox(height: 8),
                        for (final item in later) ...[
                          _buildTile(item),
                          const SizedBox(height: 8),
                        ],
                      ],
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

  Widget _buildTile(UpcomingOccasionItem item) {
    return OccasionTile(
      item: item,
      onTap: () => _handleOccasionTap(item),
      trailing: item.occasion.isAutoBirthday
          ? null
          : IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              tooltip: 'Delete occasion',
              onPressed: () => _deleteOccasion(item),
            ),
    );
  }
}
