import '../../../core/utils/geo_utils.dart';
import 'nearby_site.dart';

/// Contrat de la recherche des sites proches.
///
/// Le Cubit ne connaît que ce contrat : dans les tests, on lui donne une
/// fausse version, sans réseau.
abstract interface class NearbySitesRepository {
  /// Rayon de recherche, en mètres (10 km).
  static const int radiusMeters = 10000;

  /// Les sites autour de [center], du plus proche au plus loin.
  /// Lève une `Failure` si la recherche échoue.
  Future<List<NearbySite>> around(LatLon center);
}
