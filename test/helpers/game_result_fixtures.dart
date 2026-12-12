import 'package:kenz/features/game/domain/game_result.dart';

/// Résultat de test : l'aventure Sbeitla terminée.
///
/// [solvedSteps] < 14 simule une aventure où il manque des étapes
/// (pas de certificat, règle 10).
GameResult sbeitlaResult({int solvedSteps = 14}) => GameResult(
  adventureId: 'sbeitla',
  adventureTitle: 'Le secret de Sufetula',
  score: 1340,
  duration: const Duration(hours: 2, minutes: 12),
  letters: const ['S', 'U', 'F', 'E', 'T', 'U', 'L', 'A'],
  solvedSteps: solvedSteps,
  totalSteps: 14,
  finishedAt: DateTime(2026, 12, 10, 17, 30),
);
