import 'package:equatable/equatable.dart';

import '../domain/weather_advice.dart';

/// États possibles de la carte météo (sealed : switch exhaustif dans l'UI).
sealed class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

final class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

final class WeatherLoaded extends WeatherState {
  const WeatherLoaded({
    required this.temperature,
    required this.rainProbability,
    required this.advices,
  });

  /// Température de l'heure en cours (°C), si elle est connue.
  final double? temperature;

  /// Plus forte probabilité de pluie (%) dans les 6 prochaines heures.
  final int rainProbability;

  /// Conseils déjà calculés par la couche domain (peut être vide).
  final List<WeatherAdvice> advices;

  @override
  List<Object?> get props => [temperature, rainProbability, advices];
}

final class WeatherError extends WeatherState {
  const WeatherError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
