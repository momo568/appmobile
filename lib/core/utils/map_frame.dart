import 'geo_utils.dart';

/// Cadrage d'une carte selon les points à montrer.
///
/// `sealed` : le widget de carte fait un `switch` exhaustif sur les 3 cas.
sealed class MapFrame {
  const MapFrame();

  /// Choisit le cadrage pour [points] :
  /// - aucun point → toute la Tunisie ;
  /// - un seul point (ou tous au même endroit) → zoom sur ce point ;
  /// - plusieurs points → un cadre qui les contient tous.
  static MapFrame forPoints(List<LatLon> points) {
    if (points.isEmpty) return const CountryFrame();
    final first = points.first;
    if (points.every((point) => point == first)) return PointFrame(first);
    return BoundsFrame(points);
  }
}

/// Vue de toute la Tunisie.
final class CountryFrame extends MapFrame {
  const CountryFrame();

  /// Centre approximatif de la Tunisie.
  static const LatLon center = (lat: 34.0, lon: 9.5);
  static const double zoom = 6;
}

/// Zoom sur un seul endroit.
final class PointFrame extends MapFrame {
  const PointFrame(this.point);

  final LatLon point;

  /// Assez proche pour voir le site archéologique.
  static const double zoom = 16;
}

/// Cadre qui contient tous les points.
final class BoundsFrame extends MapFrame {
  const BoundsFrame(this.points);

  final List<LatLon> points;
}
