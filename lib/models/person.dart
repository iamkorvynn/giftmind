import 'relationship_type.dart';

/// A person whose birthdays, occasions, and gift ideas are tracked.
class Person {
  const Person({
    this.id,
    required this.name,
    required this.birthdayMillis,
    required this.relationship,
    this.notes = '',
    this.plannedBudget = 0.0,
    required this.createdAtMillis,
  });

  final int? id;
  final String name;

  /// Birthday stored as UTC epoch milliseconds.
  final int birthdayMillis;

  /// Preset or custom relationship label.
  final String relationship;

  final String notes;

  /// Non-negative planned gift budget for this person.
  final double plannedBudget;

  /// Creation timestamp stored as UTC epoch milliseconds.
  final int createdAtMillis;

  /// Initials (up to 2 characters) for avatar display.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Whether this person uses a custom (non-preset) relationship label.
  bool get hasCustomRelationship => !RelationshipPreset.isPreset(relationship);

  Person copyWith({
    int? id,
    bool clearId = false,
    String? name,
    int? birthdayMillis,
    String? relationship,
    String? notes,
    double? plannedBudget,
    int? createdAtMillis,
  }) {
    return Person(
      id: clearId ? null : (id ?? this.id),
      name: name ?? this.name,
      birthdayMillis: birthdayMillis ?? this.birthdayMillis,
      relationship: relationship ?? this.relationship,
      notes: notes ?? this.notes,
      plannedBudget: plannedBudget ?? this.plannedBudget,
      createdAtMillis: createdAtMillis ?? this.createdAtMillis,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'birthday_millis': birthdayMillis,
      'relationship': RelationshipPreset.normalize(relationship),
      'notes': notes.trim(),
      'planned_budget': plannedBudget < 0 ? 0.0 : plannedBudget,
      'created_at_millis': createdAtMillis,
    };
  }

  factory Person.fromMap(Map<String, Object?> map) {
    final rawBudget = (map['planned_budget'] as num?)?.toDouble() ?? 0.0;
    return Person(
      id: map['id'] as int?,
      name: (map['name'] as String? ?? '').trim(),
      birthdayMillis: (map['birthday_millis'] as int?) ?? 0,
      relationship: RelationshipPreset.normalize(
        map['relationship'] as String? ?? '',
      ),
      notes: (map['notes'] as String? ?? '').trim(),
      plannedBudget: rawBudget < 0 ? 0.0 : rawBudget,
      createdAtMillis: (map['created_at_millis'] as int?) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Person &&
            other.id == id &&
            other.name == name &&
            other.birthdayMillis == birthdayMillis &&
            other.relationship == relationship &&
            other.notes == notes &&
            other.plannedBudget == plannedBudget &&
            other.createdAtMillis == createdAtMillis;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        birthdayMillis,
        relationship,
        notes,
        plannedBudget,
        createdAtMillis,
      );
}
