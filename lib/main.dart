import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'app/app_bloc_observer.dart';
import 'core/network/dio_client.dart';
import 'core/services/game_sensors.dart';
import 'features/adventures/data/datasources/adventure_local_data_source.dart';
import 'features/adventures/data/datasources/adventure_remote_data_source.dart';
import 'features/adventures/data/repositories/adventure_repository_impl.dart';
import 'features/game/data/hive_progress_repository.dart';
import 'features/memories/data/hive_memory_repository.dart';
import 'features/memories/data/memory_file_store.dart';
import 'features/nearby/data/nearby_sites_remote_data_source.dart';
import 'features/nearby/data/nearby_sites_repository_impl.dart';
import 'features/places/data/place_local_data_source.dart';
import 'features/places/data/place_remote_data_source.dart';
import 'features/places/data/place_repository_impl.dart';
import 'features/profile/data/hive_result_repository.dart';
import 'features/settings/data/hive_settings_repository.dart';
import 'features/weather/data/weather_remote_data_source.dart';
import 'features/weather/data/weather_repository_impl.dart';

Future<void> main() async {
  // Obligatoire avant d'utiliser un plugin (ici Hive) avant runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Hive : stockage local, dans le dossier de l'application.
  await Hive.initFlutter();
  final settingsBox = await Hive.openBox<dynamic>(
    HiveSettingsRepository.boxName,
  );
  final placesBox = await Hive.openBox<dynamic>(PlaceLocalDataSource.boxName);
  final progressBox = await Hive.openBox<dynamic>(
    HiveProgressRepository.boxName,
  );
  final memoriesBox = await Hive.openBox<dynamic>(HiveMemoryRepository.boxName);
  final resultsBox = await Hive.openBox<dynamic>(HiveResultRepository.boxName);

  // Un seul client HTTP pour toutes les API.
  final dio = DioClient.create();

  // Affiche chaque changement d'état des Cubits dans la console.
  Bloc.observer = const AppBlocObserver();

  final settingsRepository = HiveSettingsRepository(settingsBox);

  // On assemble ici les vraies implémentations (couche data).
  runApp(
    KenzApp(
      settingsRepository: settingsRepository,
      // Aventures : notre API sur GitHub Pages, sinon la copie dans les assets.
      adventureRepository: AdventureRepositoryImpl(
        DioAdventureRemoteDataSource(dio),
        AssetAdventureLocalDataSource(rootBundle),
        // Énigmes dans la langue des réglages.
        language: settingsRepository.loadLanguage,
      ),
      placeRepository: PlaceRepositoryImpl(
        remote: PlaceRemoteDataSource(dio),
        local: PlaceLocalDataSource(placesBox),
      ),
      weatherRepository: WeatherRepositoryImpl(WeatherRemoteDataSource(dio)),
      // Partie en cours, reprise après fermeture de l'application.
      progressRepository: HiveProgressRepository(progressBox),
      // Les vrais capteurs du téléphone (le mode démo remplace le GPS).
      sensors: const GameSensors.device(),
      memoryRepository: HiveMemoryRepository(
        memoriesBox,
        AppDirectoryFileStore(),
      ),
      // Parties terminées, pour le profil.
      resultRepository: HiveResultRepository(resultsBox),
      nearbySitesRepository: NearbySitesRepositoryImpl(
        NearbySitesRemoteDataSource(dio),
        language: settingsRepository.loadLanguage,
      ),
    ),
  );
}
