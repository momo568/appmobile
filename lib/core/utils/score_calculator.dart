import 'dart:math' as math;

/// Calcul du score (règle 3 du cahier des charges).
abstract final class ScoreCalculator {
  /// Points gagnés pour une étape réussie sans indice.
  static const int pointsPerStep = 100;

  /// Points retirés pour chaque indice.
  static const int hintCost = 20;

  /// Nombre maximum d'indices par étape.
  static const int maxHints = 3;

  /// Points d'une étape réussie avec [hintsUsed] indices :
  /// 100 − 20 × indices, 3 indices comptés au maximum, jamais moins de 0.
  static int stepPoints({required int hintsUsed}) {
    final counted = hintsUsed.clamp(0, maxHints);
    return math.max(0, pointsPerStep - hintCost * counted);
  }
}
