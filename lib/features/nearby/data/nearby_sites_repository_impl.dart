import 'package:dio/dio.dart';

import '../../../core/error/failures.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/utils/geo_utils.dart';
import '../domain/nearby_site.dart';
import '../domain/nearby_sites_repository.dart';
import 'nearby_sites_remote_data_source.dart';

/// Sites proches lus sur Wikipédia (pas de cache : ils dépendent de
/// l'endroit où se trouve le joueur).
class NearbySitesRepositoryImpl implements NearbySitesRepository {
  NearbySitesRepositoryImpl(this._remote, {AppLanguage Function()? language})
    : _language = language ?? _french;

  final NearbySitesRemoteDataSource _remote;

  /// Langue choisie dans les réglages, relue à chaque recherche.
  final AppLanguage Function() _language;

  static AppLanguage _french() => AppLanguage.french;

  @override
  Future<List<NearbySite>> around(LatLon center) async {
    try {
      // D'abord la langue du joueur. Chaque Wikipédia a ses propres pages :
      // si elle ne connaît rien ici, on essaie les autres.
      // `{…}` est un ensemble : une langue n'est jamais demandée deux fois.
      for (final language in {_language().wikipedia, 'fr', 'en', 'ar'}) {
        final sites = await _remote.fetchAround(center, language: language);
        if (sites.isEmpty) continue;
        // Du plus proche au plus loin.
        return [...sites]
          ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      }
      return const [];
    } on DioException {
      throw const NetworkFailure(
        'Pas de connexion : impossible de chercher les sites autour de toi.',
      );
    }
  }
}
