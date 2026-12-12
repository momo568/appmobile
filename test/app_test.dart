import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/app.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/adventure_fixtures.dart';
import 'helpers/fake_nearby_sites_repository.dart';
import 'helpers/in_memory_progress_repository.dart';
import 'helpers/in_memory_result_repository.dart';
import 'helpers/in_memory_memory_repository.dart';
import 'helpers/in_memory_settings_repository.dart';
import 'helpers/mocks.dart';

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

void main() {
  // `any()` sur un record LatLon : mocktail a besoin d'une valeur d'exemple.
  setUpAll(() => registerFallbackValue((lat: 0.0, lon: 0.0)));

  testWidgets("démarre sur l'onglet Aventures avec les 3 onglets", (
    tester,
  ) async {
    // Taille d'un téléphone : la barre de navigation est en bas.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Aventures'),
      ),
      findsOneWidget,
    );
    expect(find.text('Carte'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Le secret de Sufetula'), findsOneWidget);
  });

  testWidgets("toucher une aventure ouvre son détail (Hero), puis le jeu", (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // L'écran de test est petit : on fait défiler jusqu'à la carte.
    await tester.ensureVisible(find.text('Le secret de Sufetula'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Le secret de Sufetula'));
    // Pendant la transition, l'image vole de la liste vers le détail.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Hero), findsWidgets);
    await tester.pumpAndSettle();

    // Détail : plus de barre d'onglets, le bouton « Commencer » est là.
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text("CE QUI T'ATTEND"), findsOneWidget);
    expect(find.text("Commencer l'aventure"), findsOneWidget);

    await tester.tap(find.text("Commencer l'aventure"));
    await tester.pumpAndSettle();
    expect(find.text('ÉNIGME'), findsOneWidget);
  });

  testWidgets("toucher « Carte » ouvre l'onglet Carte", (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carte'));
    await tester.pumpAndSettle();

    expect(find.text('Mes souvenirs'), findsOneWidget);
    expect(find.text('Aucun souvenir pour l’instant'), findsOneWidget);
  });

  testWidgets('les réglages passent l’application en thème sombre', (
    tester,
  ) async {
    final settings = InMemorySettingsRepository();
    await tester.pumpWidget(buildApp(settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Thème'), findsOneWidget);

    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(settings.saved, ThemePreference.dark);
  });
}
