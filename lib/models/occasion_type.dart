/// Categories of yearly recurring occasions tracked in GiftMind.
enum OccasionType {
  birthday('birthday', 'Birthday'),
  anniversary('anniversary', 'Anniversary'),
  custom('custom', 'Custom');

  const OccasionType(this.key, this.label);

  /// Stable persistence key stored in SQLite.
  final String key;

  /// User-facing label.
  final String label;

  /// Parses a stored [key] into an [OccasionType], defaulting to [custom].
  static OccasionType fromKey(String? key) {
    if (key == null) return OccasionType.custom;
    final normalized = key.trim().toLowerCase();
    for (final type in values) {
      if (type.key == normalized) {
        return type;
      }
    }
    return OccasionType.custom;
  }
}
