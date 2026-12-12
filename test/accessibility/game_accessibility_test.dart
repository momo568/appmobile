import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/core/utils/geo_utils.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/adventures/domain/repositories/adventure_repository.dart';
import 'package:kenz/features/game/domain/progress_repository.dart';
import 'package:kenz/features/game/presentation/challenges/challenge_view.dart';
import 'package:kenz/features/game/presentation/screens/game_screen.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';
import 'package:kenz/features/settings/presentation/settings_cubit.dart';

import '../helpers/adventure_fixtures.dart';
import '../helpers/in_memory_progress_repository.dart';
import '../helpers/in_memory_settings_repository.dart';

/// Règle 6 (accessibilité) sur les écrans du jeu et les défis de Mahmoud :
/// cibles de 48 dp, boutons nommés pour TalkBack et contraste du texte,
/// en thème clair puis en thème sombre.
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// Écran de test à la taille d'un téléphone (360 × 800 dp).
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  late FakeLocationService location;
  late FakeCompassService compass;

  setUp(() {
    location = FakeLocationService();
    compass = FakeCompassService();
  });

  tearDown(() async {
    await location.dispose();
    await compass.dispose();
  });

  GameSensors sensors() => GameSensors(
    location: location,
    compass: compass,
    vibration: FakeVibrationService(),
  );

  for (final (name, preference, theme) in [
    ('clair', ThemePreference.light, AppTheme.light),
    ('sombre', ThemePreference.dark, AppTheme.dark),
  ]) {
    group('thème $name', () {
      testWidgets('écran de jeu : recherche du lieu', (tester) async {
        // Arrange : préparer
        usePhoneSize(tester);
        final museum = buildAdventure().steps.first.location;
        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider<AdventureRepository>.value(
                value: FakeAdventureRepository(),
              ),
              RepositoryProvider<ProgressRepository>.value(
                value: InMemoryProgressRepository(),
              ),
              RepositoryProvider.value(value: sensors()),
            ],
            child: BlocProvider(
              create: (_) =>
                  SettingsCubit(InMemorySettingsRepository(preference)),
              child: MaterialApp(
                theme: theme,
                home: const GamePage(adventureId: 'sbeitla'),
              ),
            ),
          ),
        );
        await tester.pump();

        // Act : agir, une seule action
        location.moveTo(GeoUtils.destination(museum, 0, 120));
        await tester.pumpAndSettle();

        // Assert : vérifier
        expect(find.text('ÉNIGME'), findsOneWidget);
        await expectAccessible(tester);
      });

      for (final (label, challenge) in <(String, Challenge)>[
        (
          'boussole',
          const CompassChallenge(
            instruction: 'Oriente ton téléphone vers le nord.',
            targetHeading: 0,
            tolerance: 20,
            holdSeconds: 3,
          ),
        ),
        (
          'toucher l’image',
          const ImageTapChallenge(
            image: 'images/sbeitla/capitole.jpg',
            targetX: 0.5,
            targetY: 0.45,
            radius: 0.15,
          ),
        ),
        (
          'ordre',
          const OrderChallenge(items: ['Romains', 'Vandales', 'Byzantins']),
        ),
        (
          'puzzle',
          const PuzzleChallenge(image: 'images/sbeitla/mosaique.jpg', grid: 3),
        ),
      ]) {
        testWidgets('défi « $label »', (tester) async {
          // Arrange : préparer
          usePhoneSize(tester);

          // Act : agir, une seule action
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ChallengeView(
                    challenge: challenge,
                    onSolved: () {},
                    onFailed: () {},
                    sensors: sensors(),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();

          // Assert : vérifier
          await expectAccessible(tester);
        });
      }
    });
  }
}
