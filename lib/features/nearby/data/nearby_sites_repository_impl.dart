import 'package:dio/dio.dart';

import '../../../core/error/failures.dart';
import '../../../core/utils/geo_utils.dart';
import '../domain/nearby_site.dart';
import '../domain/nearby_sites_repository.dart';
import 'nearby_sites_remote_data_source.dart';

/// Sites proches lus sur Wikipédia (pas de cache : ils dépendent de
/// l'endroit où se trouve le joueur).
class NearbySitesRepositoryImpl implements NearbySitesRepository {
  NearbySitesRepositoryImpl(this._remote);

  final NearbySitesRemoteDataSource _remote;

  @override
  Future<List<NearbySite>> around(LatLon center) async {
    try {
      final sites = await _remote.fetchAround(center);
      // Du plus proche au plus loin.
      return [...sites]
        ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    } on DioException {
      throw const NetworkFailure(
        'Pas de connexion : impossible de chercher les sites autour de toi.',
      );
    }
  }
}
