import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/weather/data/weather_model.dart';

void main() {
  group('WeatherModel.fromJson', () {
    // Extrait d'une réponse de l'API Open-Meteo pour Sbeitla.
    final json = <String, dynamic>{
      'latitude': 35.24,
      'longitude': 9.12,
      'timezone': 'Africa/Tunis',
      'hourly': {
        'time': ['2026-12-10T14:00', '2026-12-10T15:00', '2026-12-10T16:00'],
        'temperature_2m': [18.4, null, 17],
        'precipitation_probability': [10, 20, null],
      },
    };

    test("lit les heures, la température et la pluie", () {
      final weather = WeatherModel.fromJson(json);

      expect(weather.hours.first, (
        time: DateTime(2026, 12, 10, 14),
        temperature: 18.4,
        rainProbability: 10,
      ));
    });

    test('heure sans température ignorée, pluie absente comptée 0 %', () {
      final weather = WeatherModel.fromJson(json);

      expect(weather.hours, hasLength(2));
      expect(weather.hours.last.temperature, 17.0);
      expect(weather.hours.last.rainProbability, 0);
    });

    test('température et pluie maximum autour de 14 h 30', () {
      final weather = WeatherModel.fromJson(json);
      final now = DateTime(2026, 12, 10, 14, 30);

      expect(weather.temperatureAt(now), 18.4);
      expect(weather.maxRainProbability(now, const Duration(hours: 6)), 10);
    });
  });
}
