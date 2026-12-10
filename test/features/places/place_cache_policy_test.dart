import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/places/domain/place_cache_policy.dart';

void main() {
  group('PlaceCachePolicy (cache de 7 jours)', () {
    final now = DateTime(2026, 12, 10, 12);

    test('enregistré il y a 6 jours : encore valable', () {
      final savedAt = now.subtract(const Duration(days: 6));
      expect(PlaceCachePolicy.isFresh(savedAt: savedAt, now: now), isTrue);
    });

    test('enregistré il y a 7 jours pile : périmé', () {
      final savedAt = now.subtract(const Duration(days: 7));
      expect(PlaceCachePolicy.isFresh(savedAt: savedAt, now: now), isFalse);
    });
  });
}
