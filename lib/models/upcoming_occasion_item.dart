import 'occasion.dart';
import 'person.dart';

/// Enriched upcoming occasion entry with next local date, countdown, and age.
class UpcomingOccasionItem {
  const UpcomingOccasionItem({
    required this.occasion,
    this.person,
    required this.nextOccurrenceLocal,
    required this.daysUntil,
    this.turningAge,
  });

  final Occasion occasion;
  final Person? person;
  final DateTime nextOccurrenceLocal;
  final int daysUntil;

  /// Age the person is turning on this occurrence (birthdays only).
  final int? turningAge;

  String get displayTitle {
    if (person != null && occasion.isAutoBirthday) {
      return "${person!.name}'s Birthday";
    }
    return occasion.title;
  }

  String get countdownLabel {
    if (daysUntil == 0) return 'Today!';
    if (daysUntil == 1) return 'Tomorrow';
    return 'In $daysUntil days';
  }

  bool get isToday => daysUntil == 0;
  bool get isWithin7Days => daysUntil >= 0 && daysUntil <= 7;
  bool get isWithin30Days => daysUntil >= 0 && daysUntil <= 30;
}
