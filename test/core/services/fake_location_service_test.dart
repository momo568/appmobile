import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/utils/geo_utils.dart';

void main() {
  const LatLon museum = (lat: 35.2400, lon: 9.1225);

  group('FakeLocationService', () {
    late FakeLocationService location;

    setUp(() => location = FakeLocationService());
    tearDown(() => location.dispose());

    test('sans départ, le premier pas part à 250 m et avance de 40 m', () {
      // Act : agir, une seule action
      location.moveTowards(museum, 40);

      // Assert : vérifier
      final position = location.position;
      expect(position, isNotNull);
      if (position == null) return;
      expect(GeoUtils.distanceMeters(position, museum), closeTo(210, 0.5));
    });

    test('chaque déplacement est envoyé dans le flux des positions', () async {
      // Arrange : préparer
      final fixes = <LocationFix>[];
      final subscription = location.positions().listen(fixes.add);
      await Future<void>.delayed(Duration.zero);

      // Act : agir, une seule action
      location.moveTo(museum, accuracy: 12);
      await Future<void>.delayed(Duration.zero);

      // Assert : vérifier
      expect(fixes, [(position: museum, accuracy: 12.0)]);
      await subscription.cancel();
    });

    test(
      'un nouvel abonné reçoit tout de suite la position actuelle',
      () async {
        location.moveTo(museum);

        final first = await location.positions().first;

        expect(first.position, museum);
        expect(first.accuracy, 5);
      },
    );
  });
}
