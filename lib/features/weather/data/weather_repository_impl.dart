import 'package:dio/dio.dart';

import '../../../core/error/failures.dart';
import '../../../core/utils/geo_utils.dart';
import '../domain/weather.dart';
import '../domain/weather_repository.dart';
import 'weather_remote_data_source.dart';

/// Météo Open-Meteo, sans cache : elle n'a de sens qu'à jour.
class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl(this._remote);

  final WeatherRemoteDataSource _remote;

  @override
  Future<Weather> getWeather(LatLon location) async {
    try {
      return await _remote.fetchForecast(location);
    } on DioException {
      throw const NetworkFailure('Météo indisponible (pas de connexion).');
    }
  }
}
