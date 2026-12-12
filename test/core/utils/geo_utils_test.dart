import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/utils/geo_utils.dart';

void main() {
  const LatLon origin = (lat: 0, lon: 0);

  group('GeoUtils.distanceMeters (Haversine)', () {
    test('un degré le long de l’équateur mesure environ 111,2 km', () {
      expect(
        GeoUtils.distanceMeters(origin, (lat: 0, lon: 1)),
        closeTo(111195, 1),
      );
    });

    test('Paris – Londres mesure environ 343,6 km', () {
      // Arrange : préparer
      const LatLon paris = (lat: 48.8566, lon: 2.3522);
      const LatLon london = (lat: 51.5074, lon: -0.1278);

      // Act : agir, une seule action
      final distance = GeoUtils.distanceMeters(paris, london);

      // Assert : vérifier
      expect(distance, closeTo(343556, 10));
    });

    test('à Sbeitla, le forum est à environ 256 m du musée', () {
      expect(
        GeoUtils.distanceMeters(
          (lat: 35.2403, lon: 9.1197),
          (lat: 35.2400, lon: 9.1225),
        ),
        closeTo(256.5, 0.5),
      );
    });

    test('la distance d’un point à lui-même est 0', () {
      expect(GeoUtils.distanceMeters(origin, origin), 0);
    });
  });

  group('GeoUtils.bearingDegrees (cap)', () {
    test('vers le nord : 0°', () {
      expect(
        GeoUtils.bearingDegrees(origin, (lat: 1, lon: 0)),
        closeTo(0, 1e-9),
      );
    });

    test('vers l’est : 90°', () {
      expect(
        GeoUtils.bearingDegrees(origin, (lat: 0, lon: 1)),
        closeTo(90, 1e-9),
      );
    });

    test('vers le sud : 180°', () {
      expect(
        GeoUtils.bearingDegrees(origin, (lat: -1, lon: 0)),
        closeTo(180, 1e-9),
      );
    });

    test('vers l’ouest : 270° (jamais négatif)', () {
      expect(
        GeoUtils.bearingDegrees(origin, (lat: 0, lon: -1)),
        closeTo(270, 1e-9),
      );
    });
  });

  group('GeoUtils.moveTowards', () {
    const LatLon forum = (lat: 35.2403, lon: 9.1197);
    const LatLon museum = (lat: 35.2400, lon: 9.1225);

    test('avancer de 40 m rapproche de 40 m', () {
      // Arrange : préparer
      final before = GeoUtils.distanceMeters(forum, museum);

      // Act : agir, une seule action
      final moved = GeoUtils.moveTowards(forum, museum, 40);

      // Assert : vérifier
      expect(GeoUtils.distanceMeters(forum, moved), closeTo(40, 0.1));
      expect(GeoUtils.distanceMeters(moved, museum), closeTo(before - 40, 0.1));
    });

    test('si la cible est plus proche que le pas, on arrive sur la cible', () {
      expect(GeoUtils.moveTowards(forum, museum, 1000), museum);
    });
  });

  group('CompassPoint.fromBearing', () {
    test('donne la direction en français', () {
      expect(CompassPoint.fromBearing(0).label, 'nord');
      expect(CompassPoint.fromBearing(42).label, 'nord-est');
      expect(CompassPoint.fromBearing(90).label, 'est');
      expect(CompassPoint.fromBearing(225).label, 'sud-ouest');
    });

    test('350° reste au nord (le cercle se referme)', () {
      expect(CompassPoint.fromBearing(350), CompassPoint.north);
    });
  });
}
