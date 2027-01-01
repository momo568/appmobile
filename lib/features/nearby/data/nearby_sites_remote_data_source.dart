import 'package:dio/dio.dart';

import '../../../core/config/api_config.dart';
import '../../../core/utils/geo_utils.dart';
import '../domain/nearby_site.dart';
import '../domain/nearby_sites_repository.dart';
import 'nearby_site_model.dart';

/// Appelle la géorecherche de Wikipédia avec dio.
class NearbySitesRemoteDataSource {
  NearbySitesRemoteDataSource(this._dio);

  final Dio _dio;

  /// `GET …/w/api.php?action=query&list=geosearch&gscoord=<lat>|<lon>…`
  /// sur la Wikipédia de [language]. Lève une `DioException` en cas de
  /// problème réseau.
  Future<List<NearbySite>> fetchAround(
    LatLon center, {
    String language = 'fr',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConfig.wikipediaApiUrl(language),
      queryParameters: {
        'action': 'query',
        'list': 'geosearch',
        'gscoord': '${center.lat}|${center.lon}',
        'gsradius': NearbySitesRepository.radiusMeters,
        'gslimit': 20,
        'format': 'json',
      },
    );
    final data = response.data;
    if (data == null) return const [];
    return NearbySiteModel.listFromJson(data, language: language);
  }
}
