import 'package:dio/dio.dart';

import '../../../core/config/api_config.dart';
import 'place_model.dart';

/// Appelle l'API REST de Wikipédia avec dio.
class PlaceRemoteDataSource {
  PlaceRemoteDataSource(this._dio);

  final Dio _dio;

  /// `GET https://fr.wikipedia.org/api/rest_v1/page/summary/<titre>`.
  /// Lève une `DioException` en cas de problème réseau.
  Future<PlaceModel> fetchSummary(String wikiTitle) async {
    // Dans une adresse Wikipédia, les espaces deviennent des « _ ».
    final path = Uri.encodeComponent(wikiTitle.replaceAll(' ', '_'));
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiConfig.wikipediaSummaryUrl}/$path',
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Réponse vide de Wikipédia',
      );
    }
    return PlaceModel.fromJson(data);
  }
}
