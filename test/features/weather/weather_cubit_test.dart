import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/weather/domain/weather.dart';
import 'package:kenz/features/weather/domain/weather_advice.dart';
import 'package:kenz/features/weather/presentation/weather_cubit.dart';
import 'package:kenz/features/weather/presentation/weather_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  group('WeatherCubit', () {
    const sbeitla = (lat: 35.2403, lon: 9.1197);
    final now = DateTime(2026, 12, 10, 14, 30);
    final rainyWeather = Weather(
      hours: [
        (
          time: DateTime(2026, 12, 10, 14),
          temperature: 18.4,
          rainProbability: 60,
        ),
      ],
    );
    late MockWeatherRepository repository;

    setUp(() => repository = MockWeatherRepository());

    blocTest<WeatherCubit, WeatherState>(
      'calcule la température, la pluie et le conseil « parapluie »',
      setUp: () =>
          when(() => repository.getWeather(sbeitla))
              .thenAnswer((_) async => rainyWeather),
      build: () => WeatherCubit(repository, clock: () => now),
      act: (cubit) => cubit.load(sbeitla),
      expect: () => [
        const WeatherLoaded(
          temperature: 18.4,
          rainProbability: 60,
          advices: [WeatherAdvice.umbrella],
        ),
      ],
    );

    blocTest<WeatherCubit, WeatherState>(
      'pas de réseau : WeatherError avec le message de la Failure',
      setUp: () =>
          when(() => repository.getWeather(sbeitla))
              .thenThrow(const NetworkFailure('Météo indisponible.')),
      build: () => WeatherCubit(repository, clock: () => now),
      act: (cubit) => cubit.load(sbeitla),
      expect: () => [const WeatherError('Météo indisponible.')],
    );
  });
}
