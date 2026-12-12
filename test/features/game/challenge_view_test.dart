import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/adventures/domain/entities/step_type.dart';
import 'package:kenz/features/game/presentation/challenges/challenge_view.dart';

/// Un défi de chaque type (14 en tout).
const List<Challenge> oneChallengePerType = [
  GpsChallenge(),
  QrChallenge(qrCode: 'KENZ-01'),
  CompassChallenge(
    instruction: 'Tourne-toi vers le nord.',
    targetHeading: 0,
    tolerance: 20,
    holdSeconds: 3,
  ),
  PhotoChallenge(instruction: 'Prends une photo.'),
  PuzzleChallenge(image: 'images/sbeitla/mosaique.jpg', grid: 3),
  AnagramChallenge(scrambled: 'MURFO', answers: ['forum']),
  QuizChallenge(choices: ['A', 'B'], answerIndex: 0),
  VoiceChallenge(answers: ['forum'], locale: 'fr_FR'),
  ImageTapChallenge(
    image: 'images/sbeitla/capitole.jpg',
    targetX: 0.5,
    targetY: 0.5,
    radius: 0.1,
  ),
  OrderChallenge(items: ['Romains', 'Byzantins']),
  TextChallenge(answers: ['byzantin']),
  SoundChallenge(minSeconds: 10, minDecibels: 55),
  TrueFalseChallenge(statement: 'Le pont est romain.', answer: true),
  CodeChallenge(answers: ['sufetula']),
];

void main() {
  var solved = 0;
  var failed = 0;
  // Faux capteurs : le défi boussole n'appelle pas la vraie boussole.
  late FakeCompassService compass;

  setUp(() {
    solved = 0;
    failed = 0;
    compass = FakeCompassService();
  });

  tearDown(() => compass.dispose());

  Widget buildView(Challenge challenge) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: ChallengeView(
            challenge: challenge,
            onSolved: () => solved++,
            onFailed: () => failed++,
            sensors: GameSensors(
              location: FakeLocationService(),
              compass: compass,
              vibration: FakeVibrationService(),
            ),
          ),
        ),
      ),
    );
  }

  group('ChallengeView', () {
    test('la liste de test couvre les 14 types de défi', () {
      expect(
        oneChallengePerType.map((challenge) => challenge.type).toSet(),
        StepType.values.toSet(),
      );
    });

    // Un test par type de défi : si l'un échoue, son nom dit lequel.
    for (final challenge in oneChallengePerType) {
      testWidgets('le défi « ${challenge.type.label} » s’affiche sans erreur', (
        tester,
      ) async {
        await tester.pumpWidget(buildView(challenge));

        expect(tester.takeException(), isNull);
        expect(find.byType(ChallengeView), findsOneWidget);
      });
    }

    testWidgets('défi GPS : « Valider l’étape » appelle onSolved', (
      tester,
    ) async {
      // Arrange : préparer
      await tester.pumpWidget(buildView(const GpsChallenge()));
      expect(find.text('Bravo, tu es arrivé !'), findsOneWidget);

      // Act : agir, une seule action
      await tester.tap(find.text("Valider l'étape"));
      await tester.pump();

      // Assert : vérifier
      expect(solved, 1);
      expect(failed, 0);
    });

    testWidgets('défi provisoire : « Valider » appelle onSolved', (
      tester,
    ) async {
      // Arrange : préparer
      await tester.pumpWidget(
        buildView(const PhotoChallenge(instruction: 'Prends une photo.')),
      );
      expect(find.text('Défi « Photo »'), findsOneWidget);

      // Act : agir, une seule action
      await tester.tap(find.text('Valider'));
      await tester.pump();

      // Assert : vérifier
      expect(solved, 1);
      expect(failed, 0);
    });

    testWidgets('défi provisoire : « Simuler une erreur » appelle onFailed', (
      tester,
    ) async {
      // Arrange : préparer
      await tester.pumpWidget(
        buildView(const PhotoChallenge(instruction: 'Prends une photo.')),
      );

      // Act : agir, une seule action
      await tester.tap(find.text('Simuler une erreur'));
      await tester.pump();

      // Assert : vérifier
      expect(solved, 0);
      expect(failed, 1);
    });
  });
}
