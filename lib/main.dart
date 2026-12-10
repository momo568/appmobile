import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'app/app_bloc_observer.dart';
import 'features/settings/data/hive_settings_repository.dart';

Future<void> main() async {
  // Obligatoire avant d'utiliser un plugin (ici Hive) avant runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Hive : stockage local, dans le dossier de l'application.
  await Hive.initFlutter();
  final settingsBox = await Hive.openBox<dynamic>(
    HiveSettingsRepository.boxName,
  );

  // Affiche chaque changement d'état des Cubits dans la console.
  Bloc.observer = const AppBlocObserver();

  runApp(KenzApp(settingsRepository: HiveSettingsRepository(settingsBox)));
}
