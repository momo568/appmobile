import 'package:dio/dio.dart';

import '../../../core/config/api_config.dart';
import 'place_model.dart';

/// Appelle l'API REST de Wikipédia avec dio.
class PlaceRemoteDataSource {
  PlaceRemoteDataSource(this._dio);

  final Dio _dio;

  static final RegExp _languagePrefix = RegExp('^(fr|en|ar):');

  /// `GET https://fr.wikipedia.org/api/rest_v1/page/summary/<titre>`.
  ///
  /// Un titre peut commencer par une langue, comme dans les liens de
  /// Wikipédia : `ar:سبيطلة` cherche sur `ar.wikipedia.org`.
  /// Lève une `DioException` en cas de problème réseau.
  Future<PlaceModel> fetchSummary(String wikiTitle) async {
    final match = _languagePrefix.firstMatch(wikiTitle);
    final language = match?.group(1) ?? 'fr';
    final title = wikiTitle.substring(match?.end ?? 0);
    // Dans une adresse Wikipédia, les espaces deviennent des « _ ».
    final path = Uri.encodeComponent(title.replaceAll(' ', '_'));
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiConfig.wikipediaSummaryUrl(language)}/$path',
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
