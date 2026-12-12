import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/utils/score_calculator.dart';

void main() {
  group('ScoreCalculator.stepPoints (règle 3)', () {
    test('sans indice : 100 points', () {
      expect(ScoreCalculator.stepPoints(hintsUsed: 0), 100);
    });

    test('chaque indice coûte 20 points', () {
      expect(ScoreCalculator.stepPoints(hintsUsed: 1), 80);
      expect(ScoreCalculator.stepPoints(hintsUsed: 3), 40);
    });

    test('3 indices au maximum sont comptés', () {
      expect(ScoreCalculator.stepPoints(hintsUsed: 5), 40);
    });

    test('jamais moins de 0 point', () {
      expect(ScoreCalculator.stepPoints(hintsUsed: 3), greaterThanOrEqualTo(0));
      expect(ScoreCalculator.stepPoints(hintsUsed: -2), 100);
    });
  });
}
