import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/upcoming_occasion_item.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import 'app_motion.dart';

/// Interactive monthly calendar highlighting days that have recurring occasions.
class MonthCalendarCard extends StatelessWidget {
  const MonthCalendarCard({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.occasions,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDate;
  final List<UpcomingOccasionItem> occasions;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  static const _weekdayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final year = focusedMonth.year;
    final month = focusedMonth.month;
    final firstOfMonth = DateTime(year, month, 1);
    final leadingBlanks = firstOfMonth.weekday - 1;
    final totalDays = DateTimeUtils.daysInMonth(year, month);

    final daysWithEvents = <int>{};
    for (final item in occasions) {
      final resolved = DateTimeUtils.resolveYearlyDate(
        year,
        item.nextOccurrenceLocal.month,
        item.nextOccurrenceLocal.day,
      );
      if (resolved.month == month) {
        daysWithEvents.add(resolved.day);
      }
    }

    final totalCells = leadingBlanks + totalDays;
    final rowCount = (totalCells / 7).ceil();
    final textMuted = AppColors.adaptiveTextMuted(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: onPreviousMonth,
                  icon: const Icon(PhosphorIconsRegular.caretLeft, size: 20),
                ),
                AnimatedSwitcher(
                  duration: AppMotion.enabled(context)
                      ? AppMotion.micro
                      : Duration.zero,
                  child: Text(
                    DateTimeUtils.formatMonthYear(year, month),
                    key: ValueKey('$year-$month'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: onNextMonth,
                  icon: const Icon(PhosphorIconsRegular.caretRight, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: _weekdayHeaders
                  .map(
                    (h) => Expanded(
                      child: Center(
                        child: Text(
                          h,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: textMuted,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 6),
            for (var r = 0; r < rowCount; r++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    for (var c = 0; c < 7; c++)
                      Expanded(
                        child: _buildDayCell(
                          context,
                          dayNumber: r * 7 + c - leadingBlanks + 1,
                          year: year,
                          month: month,
                          totalDays: totalDays,
                          hasEvent: daysWithEvents
                              .contains(r * 7 + c - leadingBlanks + 1),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context, {
    required int dayNumber,
    required int year,
    required int month,
    required int totalDays,
    required bool hasEvent,
  }) {
    if (dayNumber < 1 || dayNumber > totalDays) {
      return const SizedBox(height: 36);
    }

    final cellDate = DateTime(year, month, dayNumber);
    final isSelected = selectedDate != null &&
        selectedDate!.year == year &&
        selectedDate!.month == month &&
        selectedDate!.day == dayNumber;
    final animate = AppMotion.enabled(context);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => onSelectDate(cellDate),
      child: AnimatedContainer(
        duration: animate ? AppMotion.micro : Duration.zero,
        curve: AppMotion.easeOut,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : hasEvent
                  ? AppColors.primaryContainer.withValues(alpha: 0.75)
                  : null,
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    isSelected || hasEvent ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : hasEvent
                        ? AppColors.primaryDark
                        : AppColors.adaptiveTextPrimary(context),
              ),
            ),
            if (hasEvent)
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
