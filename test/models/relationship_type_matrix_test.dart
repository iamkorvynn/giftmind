import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/models/relationship_type.dart';

void main() {
  group('RelationshipPreset matrix', () {
    const presetCases = [
      ('family', 'Family'),
      ('FAMILY', 'Family'),
      ('  Family ', 'Family'),
      ('friend', 'Friend'),
      ('PARTNER', 'Partner'),
      ('colleague', 'Colleague'),
      ('other', 'Other'),
    ];

    for (final (input, expected) in presetCases) {
      test('normalize("$input") canonicalizes to "$expected"', () {
        expect(RelationshipPreset.normalize(input), expected);
        expect(RelationshipPreset.isPreset(input), isTrue);
      });
    }

    const customCases = [
      ('Neighbor', 'Neighbor'),
      ('  Mentor  ', 'Mentor'),
      ('Cousin', 'Cousin'),
      ('Teammate', 'Teammate'),
      ('Doctor', 'Doctor'),
      ('', 'Other'),
      ('\t  \n', 'Other'),
    ];

    for (final (input, expected) in customCases) {
      test('normalize("$input") resolves to "$expected"', () {
        expect(RelationshipPreset.normalize(input), expected);
        expect(RelationshipPreset.isPreset(input), expected == 'Other' ? input.trim().isNotEmpty : false);
      });
    }
  });
}
