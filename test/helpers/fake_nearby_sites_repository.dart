import 'package:kenz/core/error/failures.dart';
import 'package:kenz/core/utils/geo_utils.dart';
import 'package:kenz/features/nearby/domain/nearby_site.dart';
import 'package:kenz/features/nearby/domain/nearby_sites_repository.dart';

/// Faux dépôt des sites proches : renvoie [sites], ou lance [failure].
class FakeNearbySitesRepository implements NearbySitesRepository {
  FakeNearbySitesRepository({this.sites = const [], this.failure});

  List<NearbySite> sites;
  Failure? failure;

  /// Le dernier centre demandé (pour vérifier la position utilisée).
  LatLon? lastCenter;

  @override
  Future<List<NearbySite>> around(LatLon center) async {
    lastCenter = center;
    final error = failure;
    if (error != null) throw error;
    return sites;
  }
}

/// Deux sites de test autour de Sbeitla.
const forumSite = NearbySite(
  pageId: 1,
  title: 'Forum de Sufetula',
  position: (lat: 35.2398, lon: 9.1199),
  distanceMeters: 420,
);
const museumSite = NearbySite(
  pageId: 2,
  title: 'Musée de Sbeïtla',
  position: (lat: 35.2400, lon: 9.1225),
  distanceMeters: 1250,
);
