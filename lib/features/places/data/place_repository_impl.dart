import 'package:dio/dio.dart';

import '../../../core/error/failures.dart';
import '../domain/place.dart';
import '../domain/place_cache_policy.dart';
import '../domain/place_repository.dart';
import 'place_local_data_source.dart';
import 'place_remote_data_source.dart';

/// Wikipédia avec un cache Hive de 7 jours.
class PlaceRepositoryImpl implements PlaceRepository {
  PlaceRepositoryImpl({
    required this.remote,
    required this.local,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Appels à l'API Wikipédia (dio).
  final PlaceRemoteDataSource remote;

  /// Cache Hive sur le téléphone.
  final PlaceLocalDataSource local;

  /// Donne l'heure actuelle. Les tests en passent une fausse,
  /// pour vérifier la règle des 7 jours sans attendre 7 jours.
  final DateTime Function() _clock;

  @override
  Future<Place> getPlace(String wikiTitle) async {
    final now = _clock();
    final cached = local.read(wikiTitle);

    // 1. Cache de moins de 7 jours : on le renvoie, sans appel réseau.
    if (cached != null &&
        PlaceCachePolicy.isFresh(savedAt: cached.savedAt, now: now)) {
      return cached.place;
    }

    // 2. Sinon on interroge Wikipédia et on met le cache à jour.
    try {
      final place = await remote.fetchSummary(wikiTitle);
      await local.save(wikiTitle, place, now);
      return place;
    } on DioException {
      // 3. Pas de réseau : un ancien cache vaut mieux que rien (hors connexion).
      if (cached != null) return cached.place;
      throw const NetworkFailure();
    }
  }
}
