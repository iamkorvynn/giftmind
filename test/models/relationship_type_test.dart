import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/relationship_type.dart';

void main() {
  group('RelationshipPreset', () {
    test('exposes all five standard preset labels', () {
      expect(
        RelationshipPreset.presetLabels,
        ['Family', 'Friend', 'Partner', 'Colleague', 'Other'],
      );
    });

    test('isPreset matches case-insensitively and rejects custom labels', () {
      expect(RelationshipPreset.isPreset('Family'), isTrue);
      expect(RelationshipPreset.isPreset('  partner '), isTrue);
      expect(RelationshipPreset.isPreset('COLLEAGUE'), isTrue);
      expect(RelationshipPreset.isPreset('Mentor'), isFalse);
      expect(RelationshipPreset.isPreset('Neighbor'), isFalse);
    });

    test('normalize canonicalizes presets and preserves custom labels', () {
      expect(RelationshipPreset.normalize('family'), 'Family');
      expect(RelationshipPreset.normalize(' FRIEND '), 'Friend');
      expect(RelationshipPreset.normalize('Mentor'), 'Mentor');
      expect(RelationshipPreset.normalize('  Book Club  '), 'Book Club');
      expect(RelationshipPreset.normalize('   '), 'Other');
    });
  });
}
