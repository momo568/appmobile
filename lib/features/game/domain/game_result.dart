import 'package:equatable/equatable.dart';

/// Résultat d'une partie terminée : ce que l'écran du trésor affiche.
///
/// Créé par le GameCubit à la fin de l'aventure, puis envoyé à la route
/// `/play/:id/treasure` (paramètre `extra` de go_router).
final class GameResult extends Equatable {
  const GameResult({
    required this.adventureId,
    required this.adventureTitle,
    required this.score,
    required this.duration,
    required this.letters,
    required this.solvedSteps,
    required this.totalSteps,
    required this.finishedAt,
    this.hintsUsed = 0,
  });

  final String adventureId;
  final String adventureTitle;

  /// Score final : 100 points par étape, −20 par indice.
  final int score;

  /// Temps de jeu, du début de l'aventure à la dernière étape.
  final Duration duration;

  /// Lettres gagnées, dans l'ordre des étapes (ex. `['S', 'U', 'F']`).
  final List<String> letters;

  /// Nombre d'étapes réussies, et nombre total d'étapes.
  final int solvedSteps;
  final int totalSteps;

  /// Date de fin, pour le certificat.
  final DateTime finishedAt;

  /// Indices utilisés pendant toute l'aventure (pour le profil).
  final int hintsUsed;

  /// Règle 10 : le certificat n'est délivré que si toutes les étapes
  /// sont validées.
  bool get allStepsSolved => totalSteps > 0 && solvedSteps >= totalSteps;

  /// Les lettres collées : le code secret retrouvé (ex. « SUFETULA »).
  String get code => letters.join();

  @override
  List<Object?> get props => [
    adventureId,
    adventureTitle,
    score,
    duration,
    letters,
    solvedSteps,
    totalSteps,
    finishedAt,
    hintsUsed,
  ];
}
