import 'weather.dart';

/// Conseils donnés au joueur avant de partir (règle de gestion n° 15).
///
/// Ce calcul est dans la couche domain, jamais dans un widget.
enum WeatherAdvice {
  umbrella('Prenez un parapluie'),
  water("Prenez de l'eau");

  const WeatherAdvice(this.message);

  /// Texte affiché à l'écran.
  final String message;

  /// Pluie : conseil si la probabilité dépasse 50 %.
  static const int rainLimitPercent = 50;

  /// Chaleur : conseil si la température dépasse 35 °C.
  static const double heatLimitCelsius = 35;

  /// On regarde les 6 prochaines heures.
  static const Duration window = Duration(hours: 6);

  /// Les conseils pour [weather] à partir de [now]. Liste vide : rien à signaler.
  static List<WeatherAdvice> forWeather(Weather weather, DateTime now) {
    final nextHours = weather.hoursFrom(now, window);
    return [
      if (nextHours.any((hour) => hour.rainProbability > rainLimitPercent))
        WeatherAdvice.umbrella,
      if (nextHours.any((hour) => hour.temperature > heatLimitCelsius))
        WeatherAdvice.water,
    ];
  }
}
