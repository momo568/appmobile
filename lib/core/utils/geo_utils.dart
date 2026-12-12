import 'dart:math' as math;

/// Coordonnées GPS sous forme de record Dart (Dart 3).
///
/// Un record est une petite valeur immuable, sans classe à écrire :
/// `final LatLon p = (lat: 35.2403, lon: 9.1197);` puis `p.lat`, `p.lon`.
/// Deux records avec les mêmes valeurs sont égaux (`==`).
typedef LatLon = ({double lat, double lon});

/// Calculs sur des positions GPS : distance, cap, déplacement.
///
/// Logique pure (pas de Flutter, pas de capteur) : testée par des tests
/// unitaires, et utilisée par le GameCubit et le faux GPS du mode démo.
abstract final class GeoUtils {
  /// Rayon moyen de la Terre, en mètres.
  static const double earthRadius = 6371000;

  /// Distance « à vol d'oiseau » entre [from] et [to], en mètres.
  ///
  /// Formule de Haversine : elle tient compte de la courbure de la Terre.
  static double distanceMeters(LatLon from, LatLon to) {
    final lat1 = _radians(from.lat);
    final lat2 = _radians(to.lat);
    final deltaLat = _radians(to.lat - from.lat);
    final deltaLon = _radians(to.lon - from.lon);

    final a =
        math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    return 2 * earthRadius * math.asin(math.sqrt(a));
  }

  /// Cap pour aller de [from] vers [to], en degrés :
  /// 0 = nord, 90 = est, 180 = sud, 270 = ouest.
  static double bearingDegrees(LatLon from, LatLon to) {
    final lat1 = _radians(from.lat);
    final lat2 = _radians(to.lat);
    final deltaLon = _radians(to.lon - from.lon);

    final y = math.sin(deltaLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLon);
    // atan2 donne un angle entre -180° et 180° : on le ramène entre 0 et 360.
    return (_degrees(math.atan2(y, x)) + 360) % 360;
  }

  /// Point atteint en partant de [from] et en marchant [meters] mètres
  /// dans la direction [bearing] (en degrés).
  static LatLon destination(LatLon from, double bearing, double meters) {
    final angle = meters / earthRadius;
    final heading = _radians(bearing);
    final lat1 = _radians(from.lat);
    final lon1 = _radians(from.lon);

    final lat2 = math.asin(
      math.sin(lat1) * math.cos(angle) +
          math.cos(lat1) * math.sin(angle) * math.cos(heading),
    );
    final lon2 =
        lon1 +
        math.atan2(
          math.sin(heading) * math.sin(angle) * math.cos(lat1),
          math.cos(angle) - math.sin(lat1) * math.sin(lat2),
        );
    return (lat: _degrees(lat2), lon: _degrees(lon2));
  }

  /// Avance de [meters] mètres de [from] vers [to], sans dépasser [to].
  /// Utilisé par le faux GPS du mode démo (« Avancer de 40 m »).
  static LatLon moveTowards(LatLon from, LatLon to, double meters) {
    if (distanceMeters(from, to) <= meters) return to;
    return destination(from, bearingDegrees(from, to), meters);
  }

  static double _radians(double degrees) => degrees * math.pi / 180;
  static double _degrees(double radians) => radians * 180 / math.pi;
}

/// Les 8 directions de la rose des vents, avec leur nom en français
/// (« Cap au nord-est » sur l'écran de jeu).
enum CompassPoint {
  north('nord'),
  northEast('nord-est'),
  east('est'),
  southEast('sud-est'),
  south('sud'),
  southWest('sud-ouest'),
  west('ouest'),
  northWest('nord-ouest');

  const CompassPoint(this.label);

  final String label;

  /// Direction la plus proche d'un cap en degrés.
  /// Chaque direction couvre 45° (par exemple le nord : de 337,5° à 22,5°).
  static CompassPoint fromBearing(double bearing) {
    final index = ((bearing % 360 + 22.5) / 45).floor() % 8;
    return values[index];
  }
}
