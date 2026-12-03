import 'gift_status.dart';

/// A gift idea associated with a [Person] and optionally an [Occasion].
class GiftIdea {
  const GiftIdea({
    this.id,
    required this.personId,
    this.occasionId,
    required this.title,
    this.estimatedPrice = 0.0,
    this.storeOrLink = '',
    this.status = GiftStatus.idea,
    this.givenAtMillis,
    this.notes = '',
    required this.createdAtMillis,
  });

  final int? id;
  final int personId;
  final int? occasionId;
  final String title;

  /// Non-negative estimated or actual price. 0 means no price entered.
  final double estimatedPrice;

  final String storeOrLink;
  final GiftStatus status;

  /// UTC epoch milliseconds when the gift was marked [GiftStatus.given].
  final int? givenAtMillis;

  final String notes;

  /// UTC epoch milliseconds when the gift idea was created.
  final int createdAtMillis;

  /// Whether this gift has a positive price and should count in price averages.
  bool get hasPrice => estimatedPrice > 0;

  /// Whether this gift counts toward spent budget totals (Bought or Given).
  bool get countsTowardSpent => status.countsTowardSpent;

  /// Returns a copy advanced to the next status, recording [givenAtMillis] when
  /// transitioning to [GiftStatus.given].
  GiftIdea advanceStatus({int? nowMillis}) {
    final next = status.nextStatus;
    if (next == null) return this;
    final timestamp = nowMillis ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    return copyWith(
      status: next,
      givenAtMillis: next == GiftStatus.given ? timestamp : null,
      clearGivenAt: next != GiftStatus.given,
    );
  }

  GiftIdea copyWith({
    int? id,
    bool clearId = false,
    int? personId,
    int? occasionId,
    bool clearOccasionId = false,
    String? title,
    double? estimatedPrice,
    String? storeOrLink,
    GiftStatus? status,
    int? givenAtMillis,
    bool clearGivenAt = false,
    String? notes,
    int? createdAtMillis,
  }) {
    return GiftIdea(
      id: clearId ? null : (id ?? this.id),
      personId: personId ?? this.personId,
      occasionId: clearOccasionId ? null : (occasionId ?? this.occasionId),
      title: title ?? this.title,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      storeOrLink: storeOrLink ?? this.storeOrLink,
      status: status ?? this.status,
      givenAtMillis: clearGivenAt ? null : (givenAtMillis ?? this.givenAtMillis),
      notes: notes ?? this.notes,
      createdAtMillis: createdAtMillis ?? this.createdAtMillis,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'person_id': personId,
      'occasion_id': occasionId,
      'title': title.trim(),
      'estimated_price': estimatedPrice < 0 ? 0.0 : estimatedPrice,
      'store_or_link': storeOrLink.trim(),
      'status': status.key,
      'given_at_millis': status == GiftStatus.given ? givenAtMillis : null,
      'notes': notes.trim(),
      'created_at_millis': createdAtMillis,
    };
  }

  factory GiftIdea.fromMap(Map<String, Object?> map) {
    final rawPrice = (map['estimated_price'] as num?)?.toDouble() ?? 0.0;
    final parsedStatus = GiftStatus.fromKey(map['status'] as String?);
    return GiftIdea(
      id: map['id'] as int?,
      personId: (map['person_id'] as int?) ?? 0,
      occasionId: map['occasion_id'] as int?,
      title: (map['title'] as String? ?? '').trim(),
      estimatedPrice: rawPrice < 0 ? 0.0 : rawPrice,
      storeOrLink: (map['store_or_link'] as String? ?? '').trim(),
      status: parsedStatus,
      givenAtMillis: parsedStatus == GiftStatus.given
          ? map['given_at_millis'] as int?
          : null,
      notes: (map['notes'] as String? ?? '').trim(),
      createdAtMillis: (map['created_at_millis'] as int?) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GiftIdea &&
            other.id == id &&
            other.personId == personId &&
            other.occasionId == occasionId &&
            other.title == title &&
            other.estimatedPrice == estimatedPrice &&
            other.storeOrLink == storeOrLink &&
            other.status == status &&
            other.givenAtMillis == givenAtMillis &&
            other.notes == notes &&
            other.createdAtMillis == createdAtMillis;
  }

  @override
  int get hashCode => Object.hash(
        id,
        personId,
        occasionId,
        title,
        estimatedPrice,
        storeOrLink,
        status,
        givenAtMillis,
        notes,
        createdAtMillis,
      );
}
