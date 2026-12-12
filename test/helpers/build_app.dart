import 'package:kenz/app/app.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:mocktail/mocktail.dart';

import 'adventure_fixtures.dart';
import 'fake_nearby_sites_repository.dart';
import 'in_memory_memory_repository.dart';
import 'in_memory_progress_repository.dart';
import 'in_memory_result_repository.dart';
import 'in_memory_settings_repository.dart';
import 'mocks.dart';

/// L'application avec de fausses versions de tous les repositories.
/// Wikipédia et la météo répondent « pas de réseau » : les tests
/// n'appellent jamais Internet.
KenzApp buildApp([InMemorySettingsRepository? settings]) {
  final places = MockPlaceRepository();
  final weather = MockWeatherRepository();
  when(() => places.getPlace(any())).thenThrow(const NetworkFailure());
  when(() => weather.getWeather(any())).thenThrow(const NetworkFailure());
  return KenzApp(
    settingsRepository: settings ?? InMemorySettingsRepository(),
    adventureRepository: FakeAdventureRepository(),
    placeRepository: places,
    weatherRepository: weather,
    progressRepository: InMemoryProgressRepository(),
    sensors: GameSensors(
      location: FakeLocationService(),
      compass: FakeCompassService(),
      vibration: FakeVibrationService(),
    ),
    memoryRepository: InMemoryMemoryRepository(),
    resultRepository: InMemoryResultRepository(),
    nearbySitesRepository: FakeNearbySitesRepository(),
  );
}
