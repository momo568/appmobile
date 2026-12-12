import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/game/domain/progress.dart';

import '../../helpers/adventure_fixtures.dart';

void main() {
  group('Progress', () {
    final adventure = buildAdventure();
    final firstStep = adventure.steps[0];
    final secondStep = adventure.steps[1];
    late Progress progress;

    setUp(() {
      progress = Progress.start(
        adventureId: adventure.id,
        startedAt: DateTime(2026, 12, 12, 9),
      );
    });

    test('une aventure commence à la première étape, avec 0 point', () {
      expect(progress.currentStepIndex, 0);
      expect(progress.score, 0);
      expect(progress.isFinished(adventure), isFalse);
    });

    test(
      'réussir une étape donne 100 points, sa lettre et l’étape suivante',
      () {
        // Act : agir, une seule action
        final next = progress.solve(firstStep);

        // Assert : vérifier
        expect(next.score, 100);
        expect(next.letters, ['S']);
        expect(next.solvedSteps, [1]);
        expect(next.currentStepIndex, 1);
      },
    );

    test('un indice coûte 20 points sur l’étape', () {
      final next = progress.withHint().solve(firstStep);

      expect(next.score, 80);
      expect(next.totalHintsUsed, 1);
    });

    test('les indices repartent de 0 à l’étape suivante', () {
      final next = progress.withHint().withHint().solve(firstStep);

      expect(next.hintsUsed, 0);
      expect(next.totalHintsUsed, 2);
    });

    test('règle 5 : après une erreur, il reste 30 s à attendre', () {
      // Arrange : préparer
      final now = DateTime(2026, 12, 12, 10);

      // Act : agir, une seule action
      final waiting = progress.waitUntil(now.add(const Duration(seconds: 30)));

      // Assert : vérifier
      expect(waiting.secondsBeforeRetry(now), 30);
    });

    test('règle 5 : 0,2 s restante compte comme 1 seconde', () {
      final now = DateTime(2026, 12, 12, 10);
      final waiting = progress.waitUntil(
        now.add(const Duration(milliseconds: 200)),
      );

      expect(waiting.secondsBeforeRetry(now), 1);
    });

    test('règle 5 : une fois l’heure passée, on peut réessayer', () {
      final now = DateTime(2026, 12, 12, 10);
      final waiting = progress.waitUntil(now);

      expect(waiting.secondsBeforeRetry(now), 0);
    });

    test('un indice pendant l’attente ne l’annule pas', () {
      final now = DateTime(2026, 12, 12, 10);
      final waiting = progress
          .waitUntil(now.add(const Duration(seconds: 30)))
          .withHint();

      expect(waiting.secondsBeforeRetry(now), 30);
    });

    test('réussir l’étape efface l’attente', () {
      final now = DateTime(2026, 12, 12, 10);
      final next = progress
          .waitUntil(now.add(const Duration(seconds: 30)))
          .solve(firstStep);

      expect(next.retryAt, isNull);
      expect(next.secondsBeforeRetry(now), 0);
    });

    test('après la dernière étape, l’aventure est finie', () {
      final finished = progress.solve(firstStep).solve(secondStep);

      expect(finished.isFinished(adventure), isTrue);
    });

    test('le résultat contient le score, le temps et le code', () {
      // Arrange : préparer
      final finished = progress.withHint().solve(firstStep).solve(secondStep);

      // Act : agir, une seule action
      final result = finished.toResult(
        adventure,
        finishedAt: DateTime(2026, 12, 12, 10, 30),
      );

      // Assert : vérifier
      expect(result.score, 180);
      expect(result.duration, const Duration(hours: 1, minutes: 30));
      expect(result.code, 'SU');
      expect(result.allStepsSolved, isTrue);
      expect(result.hintsUsed, 1);
    });
  });
}
