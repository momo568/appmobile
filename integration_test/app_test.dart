import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kenz/app/app.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/core/utils/geo_utils.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_step.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/places/domain/place.dart';
import 'package:kenz/features/places/domain/place_repository.dart';
import 'package:kenz/features/weather/domain/weather.dart';
import 'package:kenz/features/weather/domain/weather_repository.dart';

import '../test/helpers/adventure_fixtures.dart';
import '../test/helpers/fake_nearby_sites_repository.dart';
import '../test/helpers/in_memory_memory_repository.dart';
import '../test/helpers/in_memory_progress_repository.dart';
import '../test/helpers/in_memory_result_repository.dart';
import '../test/helpers/in_memory_settings_repository.dart';

/// Test d'intégration (cours « Tests et CI/CD ») : une aventure complète,
/// comme un vrai joueur, sur un téléphone ou un émulateur.
///
/// Lancer : `flutter test integration_test` (avec un appareil branché).
///
/// Tout est faux sauf l'application : un faux repository (2 étapes),
/// un faux GPS qu'on déplace à la main, et pas de réseau.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // L'aventure du test : 2 étapes.
  const LatLon museum = (lat: 35.2400, lon: 9.1225);
  const LatLon forum = (lat: 35.2403, lon: 9.1197);
  final adventure = buildAdventure(
    steps: const [
      // Étape 1 : type gps, l'arrivée à moins de 30 m suffit.
      AdventureStep(
        order: 1,
        name: 'Musée',
        location: museum,
        riddle: 'Passe par la maison des trésors.',
        hints: ['Près de l’entrée.'],
        challenge: GpsChallenge(),
        letter: 'S',
      ),
      // Étape 2 : un quiz à réussir sur place.
      AdventureStep(
        order: 2,
        name: 'Forum',
        location: forum,
        riddle: 'Le cœur de la ville.',
        hints: [],
        challenge: QuizChallenge(
          choices: ['Le forum', 'Le théâtre'],
          answerIndex: 0,
        ),
        letter: 'U',
      ),
    ],
  );

  testWidgets('aventure complète : liste → détail → jeu → défi → trésor', (
    tester,
  ) async {
    // Arrange : préparer l'application avec les fausses données.
    final location = FakeLocationService();
    addTearDown(location.dispose);
    await tester.pumpWidget(
      KenzApp(
        settingsRepository: InMemorySettingsRepository(),
        adventureRepository: FakeAdventureRepository(adventures: [adventure]),
        placeRepository: const _OfflinePlaces(),
        weatherRepository: const _OfflineWeather(),
        progressRepository: InMemoryProgressRepository(),
        sensors: GameSensors(
          location: location,
          compass: FakeCompassService(),
          vibration: FakeVibrationService(),
        ),
        // Souvenirs : aucun au départ (onglet Carte).
        memoryRepository: InMemoryMemoryRepository(),
        // Profil : la partie y est enregistrée à l'ouverture du trésor.
        resultRepository: InMemoryResultRepository(),
        // Sites à proximité : aucun (pas de réseau dans le test).
        nearbySitesRepository: FakeNearbySitesRepository(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Liste des aventures → détail.
    final card = find.text('Le secret de Sufetula');
    expect(card, findsOneWidget);
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();

    // 2. Détail → jeu (le bouton est fixé en bas de l'écran).
    await tester.tap(find.text("Commencer l'aventure"));
    await tester.pumpAndSettle();
    expect(find.text('ÉNIGME'), findsOneWidget);
    expect(find.text('Passe par la maison des trésors.'), findsOneWidget);

    // 3. Étape 1 (gps) : on marche jusqu'au musée.
    location.moveTo(GeoUtils.destination(museum, 0, 150));
    await tester.pumpAndSettle();
    expect(find.text('150 m'), findsOneWidget);
    location.moveTo(GeoUtils.destination(museum, 0, 10));
    await tester.pumpAndSettle();
    expect(find.text('Lieu découvert !'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    // 4. Étape 2 (quiz) : arrivée au forum, puis le défi.
    expect(find.text('Le cœur de la ville.'), findsOneWidget);
    location.moveTo(GeoUtils.destination(forum, 90, 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Relever le défi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Le forum'));
    await tester.pumpAndSettle();
    expect(find.text('Lieu découvert !'), findsOneWidget);

    // 5. Le trésor.
    await tester.tap(find.text('Ouvrir le trésor'));
    await tester.pumpAndSettle();

    // Assert : vérifier le résultat (2 étapes × 100 points, code « SU »).
    expect(find.text('Trésor trouvé !'), findsOneWidget);
    expect(find.text('200'), findsWidgets);
    expect(find.text('Certificat d’explorateur'), findsOneWidget);
  });
}

/// Wikipédia sans réseau : le détail affiche son message d'erreur.
class _OfflinePlaces implements PlaceRepository {
  const _OfflinePlaces();

  @override
  Future<Place> getPlace(String wikiTitle) async =>
      throw const NetworkFailure();
}

/// Open-Meteo sans réseau.
class _OfflineWeather implements WeatherRepository {
  const _OfflineWeather();

  @override
  Future<Weather> getWeather(LatLon location) async =>
      throw const NetworkFailure();
}
