import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/weather/domain/weather.dart';
import 'package:kenz/features/weather/domain/weather_advice.dart';

void main() {
  group('WeatherAdvice (règle n° 15)', () {
    // Il est 14 h 30 : on regarde de 14 h à 19 h (6 heures).
    final now = DateTime(2026, 12, 10, 14, 30);

    /// 12 heures de prévisions à 20 °C et 10 % de pluie, à partir de 14 h,
    /// avec une heure différente à [hour] si on le demande.
    Weather weatherWith({
      int? hour,
      double temperature = 20,
      int rainProbability = 10,
    }) {
      return Weather(
        hours: [
          for (var h = 14; h < 26; h++)
            (
              time: DateTime(2026, 12, 10, h),
              temperature: h == hour ? temperature : 20,
              rainProbability: h == hour ? rainProbability : 10,
            ),
        ],
      );
    }

    test('pluie 60 % dans les 6 heures → « Prenez un parapluie »', () {
      final weather = weatherWith(hour: 16, rainProbability: 60);
      expect(WeatherAdvice.forWeather(weather, now), [WeatherAdvice.umbrella]);
      expect(WeatherAdvice.umbrella.message, 'Prenez un parapluie');
    });

    test("36 °C dans les 6 heures → « Prenez de l'eau »", () {
      final weather = weatherWith(hour: 15, temperature: 36);
      expect(WeatherAdvice.forWeather(weather, now), [WeatherAdvice.water]);
      expect(WeatherAdvice.water.message, "Prenez de l'eau");
    });

    test('20 °C et 10 % de pluie → aucun conseil', () {
      expect(WeatherAdvice.forWeather(weatherWith(), now), isEmpty);
    });

    test('pluie 50 % pile → aucun conseil (il faut plus de 50 %)', () {
      final weather = weatherWith(hour: 16, rainProbability: 50);
      expect(WeatherAdvice.forWeather(weather, now), isEmpty);
    });

    test('pluie 80 % dans 7 heures → hors des 6 heures, aucun conseil', () {
      final weather = weatherWith(hour: 21, rainProbability: 80);
      expect(WeatherAdvice.forWeather(weather, now), isEmpty);
    });

    test('pluie et chaleur → les deux conseils', () {
      final weather = Weather(
        hours: [
          (
            time: DateTime(2026, 12, 10, 15),
            temperature: 37,
            rainProbability: 70,
          ),
        ],
      );
      expect(WeatherAdvice.forWeather(weather, now), [
        WeatherAdvice.umbrella,
        WeatherAdvice.water,
      ]);
    });
  });
}
