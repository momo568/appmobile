import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../core/utils/geo_utils.dart';
import '../domain/weather_advice.dart';
import '../domain/weather_repository.dart';
import 'weather_state.dart';

/// ViewModel de la carte météo : charge la météo et calcule les conseils.
class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const WeatherLoading());

  final WeatherRepository _repository;

  /// Heure actuelle (remplaçable dans les tests).
  final DateTime Function() _clock;

  Future<void> load(LatLon location) async {
    // Au départ l'état est déjà « chargement » ; utile pour « Réessayer ».
    if (state is! WeatherLoading) emit(const WeatherLoading());
    try {
      final weather = await _repository.getWeather(location);
      // L'écran a été fermé pendant le chargement : on n'émet plus rien.
      if (isClosed) return;
      final now = _clock();
      emit(
        WeatherLoaded(
          temperature: weather.temperatureAt(now),
          rainProbability: weather.maxRainProbability(
            now,
            WeatherAdvice.window,
          ),
          advices: WeatherAdvice.forWeather(weather, now),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(WeatherError(failure.message));
    } catch (_) {
      if (isClosed) return;
      emit(const WeatherError('La météo est illisible.'));
    }
  }
}
