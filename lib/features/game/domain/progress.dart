import 'package:equatable/equatable.dart';

import '../../../core/utils/score_calculator.dart';
import '../../adventures/domain/entities/adventure.dart';
import '../../adventures/domain/entities/adventure_step.dart';
import 'game_result.dart';

/// Où en est le joueur dans une aventure.
///
/// Sauvegardée dans Hive après chaque changement : une aventure commencée
/// est reprise après la fermeture de l'application (règle 8).
/// Immuable : chaque action renvoie une **nouvelle** progression.
class Progress extends Equatable {
  const Progress({
    required this.adventureId,
    required this.currentStepIndex,
    required this.solvedSteps,
    required this.hintsUsed,
    required this.totalHintsUsed,
    required this.letters,
    required this.score,
    required this.startedAt,
    this.retryAt,
  });

  /// Une aventure qui commence : première étape, 0 point.
  const Progress.start({required this.adventureId, required this.startedAt})
    : currentStepIndex = 0,
      solvedSteps = const [],
      hintsUsed = 0,
      totalHintsUsed = 0,
      letters = const [],
      score = 0,
      retryAt = null;

  final String adventureId;

  /// Position de l'étape en cours dans `adventure.steps` (commence à 0).
  /// Les étapes se font dans l'ordre (règle 2).
  final int currentStepIndex;

  /// Numéros (`order`) des étapes réussies.
  final List<int> solvedSteps;

  /// Indices utilisés pour l'étape en cours.
  final int hintsUsed;

  /// Indices utilisés depuis le début de l'aventure.
  final int totalHintsUsed;

  /// Lettres du code secret gagnées, dans l'ordre.
  final List<String> letters;

  final int score;

  /// Heure de début, pour le temps de jeu.
  final DateTime startedAt;

  /// Après une mauvaise réponse : heure à partir de laquelle on peut
  /// réessayer le défi (règle 5). Sauvegardée, pour que fermer et rouvrir
  /// l'application ne permette pas de réessayer tout de suite.
  final DateTime? retryAt;

  /// Vrai quand toutes les étapes de l'aventure sont réussies.
  bool isFinished(Adventure adventure) =>
      currentStepIndex >= adventure.steps.length;

  /// Secondes à attendre à l'heure [now] avant de réessayer le défi
  /// (0 : on peut réessayer). Arrondi au-dessus : 0,2 s restante → 1 s.
  int secondsBeforeRetry(DateTime now) {
    final until = retryAt;
    if (until == null || !now.isBefore(until)) return 0;
    return (until.difference(now).inMilliseconds / 1000).ceil();
  }

  /// Mauvaise réponse : on ne peut pas réessayer avant [time].
  Progress waitUntil(DateTime time) => _copyWith(retryAt: time);

  /// Un indice de plus pour l'étape en cours.
  Progress withHint() {
    return _copyWith(
      hintsUsed: hintsUsed + 1,
      totalHintsUsed: totalHintsUsed + 1,
    );
  }

  /// L'étape en cours est réussie : on gagne ses points et sa lettre,
  /// puis on passe à l'étape suivante.
  Progress solve(AdventureStep step) {
    final letter = step.letter;
    return _copyWith(
      currentStepIndex: currentStepIndex + 1,
      solvedSteps: [...solvedSteps, step.order],
      hintsUsed: 0,
      letters: letter == null ? letters : [...letters, letter],
      score: score + ScoreCalculator.stepPoints(hintsUsed: hintsUsed),
      // Nouvelle étape : plus d'attente.
      clearRetryAt: true,
    );
  }

  /// Résultat de la partie, pour l'écran du trésor.
  GameResult toResult(Adventure adventure, {required DateTime finishedAt}) {
    return GameResult(
      adventureId: adventure.id,
      adventureTitle: adventure.title,
      score: score,
      duration: finishedAt.difference(startedAt),
      letters: letters,
      solvedSteps: solvedSteps.length,
      totalSteps: adventure.steps.length,
      finishedAt: finishedAt,
      hintsUsed: totalHintsUsed,
    );
  }

  Progress _copyWith({
    int? currentStepIndex,
    List<int>? solvedSteps,
    int? hintsUsed,
    int? totalHintsUsed,
    List<String>? letters,
    int? score,
    DateTime? retryAt,
    bool clearRetryAt = false,
  }) {
    return Progress(
      adventureId: adventureId,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      solvedSteps: solvedSteps ?? this.solvedSteps,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      totalHintsUsed: totalHintsUsed ?? this.totalHintsUsed,
      letters: letters ?? this.letters,
      score: score ?? this.score,
      startedAt: startedAt,
      retryAt: clearRetryAt ? null : (retryAt ?? this.retryAt),
    );
  }

  @override
  List<Object?> get props => [
    adventureId,
    currentStepIndex,
    solvedSteps,
    hintsUsed,
    totalHintsUsed,
    letters,
    score,
    startedAt,
    retryAt,
  ];
}
