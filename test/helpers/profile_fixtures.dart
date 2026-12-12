import 'package:kenz/features/game/domain/game_result.dart';

/// Une partie terminée, avec des valeurs simples à changer dans un test.
GameResult result({
  String adventureId = 'sbeitla',
  String title = 'Le secret de Sufetula',
  int score = 1000,
  Duration duration = const Duration(hours: 2),
  List<String> letters = const ['S', 'U', 'F'],
  int solvedSteps = 3,
  int totalSteps = 3,
  int hintsUsed = 1,
  DateTime? finishedAt,
}) => GameResult(
  adventureId: adventureId,
  adventureTitle: title,
  score: score,
  duration: duration,
  letters: letters,
  solvedSteps: solvedSteps,
  totalSteps: totalSteps,
  hintsUsed: hintsUsed,
  finishedAt: finishedAt ?? DateTime(2026, 12, 10, 17),
);
