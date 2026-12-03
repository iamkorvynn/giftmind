/// Preset relationship categories for contacts in GiftMind.
enum RelationshipPreset {
  family('Family'),
  friend('Friend'),
  partner('Partner'),
  colleague('Colleague'),
  other('Other');

  const RelationshipPreset(this.label);

  /// Human-readable display label stored in SQLite.
  final String label;

  /// All standard preset labels in display order.
  static List<String> get presetLabels =>
      values.map((e) => e.label).toList(growable: false);

  /// Returns true if [value] matches one of the built-in presets
  /// (case-insensitive).
  static bool isPreset(String value) {
    final trimmed = value.trim().toLowerCase();
    return values.any((e) => e.label.toLowerCase() == trimmed);
  }

  /// Normalizes a raw relationship string, preserving custom labels and
  /// canonicalizing preset casing, or falling back to 'Other' when blank.
  static String normalize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return other.label;
    }
    for (final preset in values) {
      if (preset.label.toLowerCase() == trimmed.toLowerCase()) {
        return preset.label;
      }
    }
    return trimmed;
  }
}
