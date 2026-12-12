import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/utils/french_format.dart';

void main() {
  group('FrenchFormat.number', () {
    test('sépare les milliers par une espace fine', () {
      expect(FrenchFormat.number(1340), '1 340');
      expect(FrenchFormat.number(1234567), '1 234 567');
    });

    test('pas d’espace sous 1 000', () {
      expect(FrenchFormat.number(0), '0');
      expect(FrenchFormat.number(980), '980');
    });
  });

  group('FrenchFormat.duration', () {
    test('plus d’une heure : « 2 h 12 »', () {
      expect(
        FrenchFormat.duration(const Duration(hours: 2, minutes: 12)),
        '2 h 12',
      );
      expect(
        FrenchFormat.duration(const Duration(hours: 1, minutes: 5)),
        '1 h 05',
      );
    });

    test('moins d’une heure : en minutes', () {
      expect(
        FrenchFormat.duration(const Duration(minutes: 12, seconds: 30)),
        '12 min',
      );
    });

    test('moins d’une minute : en secondes', () {
      expect(FrenchFormat.duration(const Duration(seconds: 45)), '45 s');
    });
  });

  test('FrenchFormat.date : « 10 déc. 2026 »', () {
    expect(FrenchFormat.date(DateTime(2026, 12, 10)), '10 déc. 2026');
    expect(FrenchFormat.date(DateTime(2027, 1, 5)), '5 janv. 2027');
  });
}
