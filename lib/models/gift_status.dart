/// Lifecycle status of a gift idea.
enum GiftStatus {
  idea('idea', 'Idea'),
  bought('bought', 'Bought'),
  given('given', 'Given');

  const GiftStatus(this.key, this.label);

  /// Stable persistence key stored in SQLite.
  final String key;

  /// User-facing status label.
  final String label;

  /// Parses a stored [key] into a [GiftStatus], defaulting to [GiftStatus.idea].
  static GiftStatus fromKey(String? key) {
    if (key == null) return GiftStatus.idea;
    final normalized = key.trim().toLowerCase();
    for (final status in values) {
      if (status.key == normalized) {
        return status;
      }
    }
    return GiftStatus.idea;
  }

  /// Returns the next status in the gifting flow, or null if already [given].
  GiftStatus? get nextStatus {
    return switch (this) {
      GiftStatus.idea => GiftStatus.bought,
      GiftStatus.bought => GiftStatus.given,
      GiftStatus.given => null,
    };
  }

  /// Whether the gift counts toward spent totals (Bought or Given).
  bool get countsTowardSpent =>
      this == GiftStatus.bought || this == GiftStatus.given;
}
