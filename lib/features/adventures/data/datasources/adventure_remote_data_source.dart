import 'package:dio/dio.dart';

import '../../../../core/config/api_config.dart';
import '../models/adventure_model.dart';
import '../models/json_reader.dart';

/// Source distante : notre API REST, le fichier JSON sur GitHub Pages.
abstract interface class AdventureRemoteDataSource {
  /// Lance une [DioException] (réseau) ou une [FormatException] (JSON invalide).
  Future<List<AdventureModel>> fetchAdventures();
}

/// Implémentation réelle, avec le client [Dio] de l'application.
class DioAdventureRemoteDataSource implements AdventureRemoteDataSource {
  const DioAdventureRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<AdventureModel>> fetchAdventures() async {
    // GET https://momo568.github.io/kenz-data/adventures.json
    final response = await _dio.get<Object>(ApiConfig.adventuresUrl);
    return AdventureModel.listFromJson(decodeJsonObject(response.data));
  }
}
