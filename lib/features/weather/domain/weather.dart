import 'package:equatable/equatable.dart';

/// Prévision pour une heure (record Dart).
typedef HourlyForecast = ({
  DateTime time,
  double temperature,
  int rainProbability,
});

/// Prévisions heure par heure pour un lieu (API Open-Meteo).
class Weather extends Equatable {
  const Weather({required this.hours});

  final List<HourlyForecast> hours;

  /// Les prévisions de l'heure en cours et des heures suivantes,
  /// sur la durée [duration]. Exemple : à 14 h 30 avec 6 h → 14 h à 19 h.
  List<HourlyForecast> hoursFrom(DateTime now, Duration duration) {
    final start = DateTime(now.year, now.month, now.day, now.hour);
    final end = start.add(duration);
    return [
      for (final hour in hours)
        if (!hour.time.isBefore(start) && hour.time.isBefore(end)) hour,
    ];
  }

  /// Plus forte probabilité de pluie (en %) sur la période, 0 si aucune donnée.
  int maxRainProbability(DateTime now, Duration duration) {
    var max = 0;
    for (final hour in hoursFrom(now, duration)) {
      if (hour.rainProbability > max) max = hour.rainProbability;
    }
    return max;
  }

  /// Température de l'heure en cours, ou `null` si elle n'est pas prévue.
  double? temperatureAt(DateTime now) {
    final current = hoursFrom(now, const Duration(hours: 1));
    return current.isEmpty ? null : current.first.temperature;
  }

  @override
  List<Object?> get props => [hours];
}
