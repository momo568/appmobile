import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/game/domain/game_result.dart';

void main() {
  GameResult buildResult({required int solvedSteps, int totalSteps = 3}) {
    return GameResult(
      adventureId: 'sbeitla',
      adventureTitle: 'Le secret de Sufetula',
      score: 260,
      duration: const Duration(minutes: 42),
      letters: const ['S', 'U', 'F'],
      solvedSteps: solvedSteps,
      totalSteps: totalSteps,
      finishedAt: DateTime(2026, 12, 11, 15),
    );
  }

  group('GameResult', () {
    test('règle 10 : toutes les étapes réussies, certificat délivré', () {
      expect(buildResult(solvedSteps: 3).allStepsSolved, isTrue);
    });

    test('règle 10 : une étape manquante, pas de certificat', () {
      expect(buildResult(solvedSteps: 2).allStepsSolved, isFalse);
    });

    test('aventure sans étape : pas de certificat', () {
      expect(
        buildResult(solvedSteps: 0, totalSteps: 0).allStepsSolved,
        isFalse,
      );
    });

    test('le code est formé par les lettres gagnées', () {
      expect(buildResult(solvedSteps: 3).code, 'SUF');
    });
  });
}
