import 'occasion_type.dart';

/// A yearly recurring occasion (birthday, anniversary, or custom event).
class Occasion {
  const Occasion({
    this.id,
    this.personId,
    required this.title,
    required this.type,
    required this.dateMillis,
    this.plannedBudget = 0.0,
    this.isAutoBirthday = false,
    this.notes = '',
    required this.createdAtMillis,
  });

  final int? id;

  /// Optional link to a [Person]; null for standalone occasions.
  final int? personId;

  final String title;
  final OccasionType type;

  /// Original/anchor date stored as UTC epoch milliseconds.
  final int dateMillis;

  /// Non-negative planned budget for this occasion.
  final double plannedBudget;

  /// Whether this occasion was automatically generated from a person's birthday.
  final bool isAutoBirthday;

  final String notes;

  /// Creation timestamp stored as UTC epoch milliseconds.
  final int createdAtMillis;

  bool get isStandalone => personId == null;

  Occasion copyWith({
    int? id,
    bool clearId = false,
    int? personId,
    bool clearPersonId = false,
    String? title,
    OccasionType? type,
    int? dateMillis,
    double? plannedBudget,
    bool? isAutoBirthday,
    String? notes,
    int? createdAtMillis,
  }) {
    return Occasion(
      id: clearId ? null : (id ?? this.id),
      personId: clearPersonId ? null : (personId ?? this.personId),
      title: title ?? this.title,
      type: type ?? this.type,
      dateMillis: dateMillis ?? this.dateMillis,
      plannedBudget: plannedBudget ?? this.plannedBudget,
      isAutoBirthday: isAutoBirthday ?? this.isAutoBirthday,
      notes: notes ?? this.notes,
      createdAtMillis: createdAtMillis ?? this.createdAtMillis,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'person_id': personId,
      'title': title.trim(),
      'type': type.key,
      'date_millis': dateMillis,
      'planned_budget': plannedBudget < 0 ? 0.0 : plannedBudget,
      'is_auto_birthday': isAutoBirthday ? 1 : 0,
      'notes': notes.trim(),
      'created_at_millis': createdAtMillis,
    };
  }

  factory Occasion.fromMap(Map<String, Object?> map) {
    final rawBudget = (map['planned_budget'] as num?)?.toDouble() ?? 0.0;
    return Occasion(
      id: map['id'] as int?,
      personId: map['person_id'] as int?,
      title: (map['title'] as String? ?? '').trim(),
      type: OccasionType.fromKey(map['type'] as String?),
      dateMillis: (map['date_millis'] as int?) ?? 0,
      plannedBudget: rawBudget < 0 ? 0.0 : rawBudget,
      isAutoBirthday: (map['is_auto_birthday'] as int? ?? 0) == 1,
      notes: (map['notes'] as String? ?? '').trim(),
      createdAtMillis: (map['created_at_millis'] as int?) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Occasion &&
            other.id == id &&
            other.personId == personId &&
            other.title == title &&
            other.type == type &&
            other.dateMillis == dateMillis &&
            other.plannedBudget == plannedBudget &&
            other.isAutoBirthday == isAutoBirthday &&
            other.notes == notes &&
            other.createdAtMillis == createdAtMillis;
  }

  @override
  int get hashCode => Object.hash(
        id,
        personId,
        title,
        type,
        dateMillis,
        plannedBudget,
        isAutoBirthday,
        notes,
        createdAtMillis,
      );
}
