import 'package:dio/dio.dart';

import '../../../core/config/api_config.dart';
import '../../../core/utils/geo_utils.dart';
import 'weather_model.dart';

/// Appelle l'API REST Open-Meteo (gratuite, sans clé) avec dio.
class WeatherRemoteDataSource {
  WeatherRemoteDataSource(this._dio);

  final Dio _dio;

  /// Lève une `DioException` en cas de problème réseau.
  Future<WeatherModel> fetchForecast(LatLon location) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConfig.openMeteoForecastUrl,
      queryParameters: {
        'latitude': location.lat,
        'longitude': location.lon,
        'hourly': 'temperature_2m,precipitation_probability',
        'timezone': 'auto',
        // 2 jours : les 6 prochaines heures sont couvertes même le soir.
        'forecast_days': 2,
      },
    );
    final data = response.data;
    if (data == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Réponse vide de Open-Meteo',
      );
    }
    return WeatherModel.fromJson(data);
  }
}
