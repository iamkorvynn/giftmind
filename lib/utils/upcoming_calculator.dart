import '../models/occasion.dart';
import '../models/occasion_type.dart';
import '../models/person.dart';
import '../models/upcoming_occasion_item.dart';
import 'date_time_utils.dart';

/// Builds, filters, and sorts upcoming recurring occasion view models.
class UpcomingCalculator {
  UpcomingCalculator._();

  /// Resolves every occasion in [occasions] to its next yearly occurrence,
  /// optionally filtering by [typeFilter], sorted soonest first.
  static List<UpcomingOccasionItem> buildUpcoming({
    required List<Occasion> occasions,
    required List<Person> people,
    OccasionType? typeFilter,
    DateTime? referenceLocal,
  }) {
    final nowLocal = DateTimeUtils.dateOnlyLocal(referenceLocal ?? DateTime.now());
    final personById = <int, Person>{
      for (final p in people)
        if (p.id != null) p.id!: p,
    };

    final items = <UpcomingOccasionItem>[];
    for (final occasion in occasions) {
      if (typeFilter != null && occasion.type != typeFilter) {
        continue;
      }

      final person = occasion.personId != null ? personById[occasion.personId!] : null;
      final originalLocal = DateTimeUtils.localDateFromUtcMillis(occasion.dateMillis);
      final nextDate = DateTimeUtils.nextYearlyOccurrence(
        originalLocal,
        referenceLocal: nowLocal,
      );
      final days = DateTimeUtils.daysUntil(nextDate, referenceLocal: nowLocal);

      int? age;
      if (occasion.type == OccasionType.birthday) {
        final birthLocal = person != null
            ? DateTimeUtils.localDateFromUtcMillis(person.birthdayMillis)
            : originalLocal;
        age = DateTimeUtils.turningAge(birthLocal, nextDate);
      }

      items.add(
        UpcomingOccasionItem(
          occasion: occasion,
          person: person,
          nextOccurrenceLocal: nextDate,
          daysUntil: days,
          turningAge: age,
        ),
      );
    }

    items.sort((a, b) {
      final daysCmp = a.daysUntil.compareTo(b.daysUntil);
      if (daysCmp != 0) return daysCmp;
      return a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase());
    });

    return items;
  }

  /// Filters [items] to those occurring within [maxDays] (inclusive).
  static List<UpcomingOccasionItem> withinDays(
    List<UpcomingOccasionItem> items,
    int maxDays,
  ) {
    return items
        .where((item) => item.daysUntil >= 0 && item.daysUntil <= maxDays)
        .toList();
  }
}
