import '../domain/weather.dart';

/// [Weather] lu depuis le JSON de l'API Open-Meteo.
class WeatherModel extends Weather {
  const WeatherModel({required super.hours});

  /// L'API renvoie trois listes de même longueur dans `hourly` :
  /// `time`, `temperature_2m` et `precipitation_probability`.
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'] as Map<String, dynamic>;
    final times = hourly['time'] as List<dynamic>;
    final temperatures = hourly['temperature_2m'] as List<dynamic>;
    final rains = hourly['precipitation_probability'] as List<dynamic>;

    final hours = <HourlyForecast>[];
    for (var i = 0; i < times.length; i++) {
      final temperature = temperatures[i] as num?;
      if (temperature == null) continue; // heure sans donnée : ignorée
      final rain = rains[i] as num?;
      hours.add((
        // Heure locale du lieu (paramètre `timezone=auto`).
        time: DateTime.parse(times[i] as String),
        temperature: temperature.toDouble(),
        rainProbability: rain?.round() ?? 0,
      ));
    }
    return WeatherModel(hours: hours);
  }
}
