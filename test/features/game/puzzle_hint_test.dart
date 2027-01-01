import 'dart:ui' show GestureSettings;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/notification_service.dart';
import 'package:kenz/core/services/shake_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_step.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/adventures/domain/repositories/adventure_repository.dart';
import 'package:kenz/features/game/domain/progress_repository.dart';
import 'package:kenz/features/game/presentation/challenges/puzzle_challenge_view.dart';
import 'package:kenz/features/game/presentation/screens/game_screen.dart';
import 'package:kenz/features/settings/presentation/settings_cubit.dart';

import '../../helpers/adventure_fixtures.dart';
import '../../helpers/in_memory_progress_repository.dart';
import '../../helpers/in_memory_settings_repository.dart';

void main() {
  // Après un indice, la page devient plus longue que l'écran : il faut
  // pouvoir faire défiler la page **et** déplacer les pièces.
  group('Puzzle après un indice, sur un téléphone', () {
    const place = (lat: 34.737001, lon: 10.762185);
    final adventure = buildAdventure(
      steps: const [
        AdventureStep(
          order: 1,
          name: 'Dar Jellouli',
          location: place,
          riddle:
              'Une riche famille vivait dans cette maison du XVIIᵉ siècle. '
              'Son patio est devenu un musée des arts et traditions. '
              'Reconstitue-le.',
          hints: ['Commence par les coins.', 'Le balcon vert est en haut.'],
          challenge: PuzzleChallenge(
            image: 'images/sfax/dar-jellouli.jpg',
            grid: 3,
          ),
          letter: 'R',
        ),
      ],
    );
    late FakeLocationService location;
    late FakeCompassService compass;
    late FakeShakeService shake;

    setUp(() {
      location = FakeLocationService();
      compass = FakeCompassService();
      shake = FakeShakeService();
    });

    tearDown(() async {
      await location.dispose();
      await compass.dispose();
      await shake.dispose();
    });

    Finder slot(int index) => find.byKey(PuzzleChallengeView.slotKey(index));

    /// « Pièce 3 » : la pièce posée sur la case [index].
    String pieceAt(WidgetTester tester, int index) {
      final label = tester.widget<Semantics>(slot(index)).properties.label;
      return (label ?? '').split(',').first;
    }

    /// Ouvre le puzzle, demande un indice, puis descend jusqu'aux pièces.
    Future<void> openPuzzleWithHint(WidgetTester tester) async {
      // Écran et sensibilité d'un vrai téléphone (1080 × 2184).
      tester.view.physicalSize = const Size(1080, 2184);
      tester.view.devicePixelRatio = 3;
      tester.view.gestureSettings = const GestureSettings(
        physicalTouchSlop: 24,
      );
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AdventureRepository>.value(
              value: FakeAdventureRepository(adventures: [adventure]),
            ),
            RepositoryProvider<ProgressRepository>.value(
              value: InMemoryProgressRepository(),
            ),
            RepositoryProvider.value(
              value: GameSensors(
                location: location,
                compass: compass,
                vibration: FakeVibrationService(),
                shake: shake,
                notification: FakeNotificationService(),
              ),
            ),
          ],
          child: BlocProvider(
            create: (_) => SettingsCubit(InMemorySettingsRepository()),
            child: const MaterialApp(home: GamePage(adventureId: 'sbeitla')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      location.moveTo(place);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Relever le défi'));
      await tester.pumpAndSettle();

      final before = [for (var i = 0; i < 9; i++) pieceAt(tester, i)];
      await tester.tap(find.text('Indice · 2'));
      await tester.pumpAndSettle();
      expect(find.text('Indice 1 : Commence par les coins.'), findsOneWidget);
      // L'indice ne mélange pas le puzzle de nouveau.
      expect([for (var i = 0; i < 9; i++) pieceAt(tester, i)], before);

      await tester.ensureVisible(slot(8));
      await tester.pumpAndSettle();
    }

    testWidgets('toucher deux pièces les échange', (tester) async {
      await openPuzzleWithHint(tester);
      final first = pieceAt(tester, 3);
      final second = pieceAt(tester, 7);

      await tester.tap(slot(3));
      await tester.pumpAndSettle();
      await tester.tap(slot(7));
      await tester.pumpAndSettle();

      expect(pieceAt(tester, 3), second);
      expect(pieceAt(tester, 7), first);
    });

    for (final (name, from, to) in [
      ('à l’horizontale', 3, 5),
      ('vers le bas', 1, 7),
      ('vers le haut', 7, 1),
    ]) {
      testWidgets('glisser une pièce $name les échange', (tester) async {
        await openPuzzleWithHint(tester);
        final first = pieceAt(tester, from);
        final second = pieceAt(tester, to);
        final start = tester.getCenter(slot(from));

        // Un doigt qui avance petit à petit, comme sur le téléphone.
        await tester.timedDragFrom(
          start,
          tester.getCenter(slot(to)) - start,
          const Duration(milliseconds: 600),
        );
        await tester.pumpAndSettle();

        expect(pieceAt(tester, from), second);
        expect(pieceAt(tester, to), first);
      });
    }
  });
}
