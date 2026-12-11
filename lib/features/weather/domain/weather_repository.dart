import '../../../core/utils/geo_utils.dart';
import 'weather.dart';

/// Contrat pour obtenir la météo d'un lieu.
abstract interface class WeatherRepository {
  /// Prévisions heure par heure autour de [location].
  /// Lève une `Failure` si la météo ne peut pas être chargée.
  Future<Weather> getWeather(LatLon location);
}
