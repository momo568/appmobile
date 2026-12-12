import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../core/utils/score_calculator.dart';
import '../../../adventures/domain/entities/adventure.dart';
import '../../../adventures/domain/entities/adventure_step.dart';
import '../../domain/game_result.dart';
import '../../domain/heat.dart';
import '../../domain/progress.dart';
import '../../domain/step_state.dart';

/// État de l'écran de jeu.
///
/// `sealed` : l'écran fait un `switch` exhaustif sur cet état. Si on
/// ajoute un état, le code ne compile plus tant qu'on ne l'affiche pas.
sealed class GameState extends Equatable {
  const GameState();
}

/// Chargement de l'aventure, de la progression et de la permission GPS.
final class GameLoading extends GameState {
  const GameLoading();

  @override
  List<Object?> get props => [];
}

/// Une partie en cours : ce que les 4 états suivants ont en commun
/// (l'en-tête de l'écran : titre, score, barre de progression).
sealed class GameInProgress extends GameState {
  const GameInProgress({
    required this.adventure,
    required this.progress,
    required this.step,
  });

  final Adventure adventure;
  final Progress progress;

  /// L'étape affichée.
  final AdventureStep step;

  /// Indices encore disponibles pour cette étape (3 au maximum).
  int get hintsLeft {
    final available = math.min(ScoreCalculator.maxHints, step.hints.length);
    return math.max(0, available - progress.hintsUsed);
  }

  /// Indices déjà révélés pour cette étape.
  List<String> get revealedHints =>
      step.hints.take(progress.hintsUsed).toList();

  @override
  List<Object?> get props => [adventure, progress, step];
}

/// Le joueur cherche le lieu : distance, cap et chaleur.
final class GameNavigating extends GameInProgress {
  const GameNavigating({
    required super.adventure,
    required super.progress,
    required super.step,
    this.stepState = const StepLocked(),
    this.bearing,
    this.heading,
    this.notificationsAllowed = true,
  });

  /// Verrouillée, tout près ou débloquée (selon la dernière position).
  final StepState stepState;

  /// Cap vers le lieu, en degrés (`null` sans position GPS).
  final double? bearing;

  /// Direction du haut du téléphone (`null` sans boussole).
  final double? heading;

  /// `false` si le joueur a refusé les notifications (règle 14) :
  /// l'écran explique qu'il ne sera pas prévenu à 50 m.
  final bool notificationsAllowed;

  /// Distance au lieu en mètres (`null` sans position GPS).
  double? get distance => switch (stepState) {
    StepLocked(:final distance) => distance,
    StepNearby(:final distance) => distance,
    StepUnlocked(:final distance) => distance,
    StepSolved() => 0,
  };

  /// Chaleur du jeu « chaud / froid » (`null` sans position GPS).
  Heat? get heat {
    final meters = distance;
    return meters == null ? null : Heat.fromDistance(meters);
  }

  GameNavigating copyWith({
    Progress? progress,
    StepState? stepState,
    double? bearing,
    double? heading,
  }) {
    return GameNavigating(
      adventure: adventure,
      progress: progress ?? this.progress,
      step: step,
      stepState: stepState ?? this.stepState,
      bearing: bearing ?? this.bearing,
      heading: heading ?? this.heading,
      notificationsAllowed: notificationsAllowed,
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    stepState,
    bearing,
    heading,
    notificationsAllowed,
  ];
}

/// Le joueur est sur le lieu et relève le défi.
final class GameChallenge extends GameInProgress {
  const GameChallenge({
    required super.adventure,
    required super.progress,
    required super.step,
    required this.attempt,
  });

  /// Numéro de l'essai (1, 2…) : l'écran recrée le défi à chaque essai,
  /// avec `ValueKey(attempt)`.
  final int attempt;

  GameChallenge copyWith({Progress? progress}) {
    return GameChallenge(
      adventure: adventure,
      progress: progress ?? this.progress,
      step: step,
      attempt: attempt,
    );
  }

  @override
  List<Object?> get props => [...super.props, attempt];
}

/// Mauvaise réponse : attente avant de réessayer (règle 5).
final class GameCooldown extends GameInProgress {
  const GameCooldown({
    required super.adventure,
    required super.progress,
    required super.step,
    required this.attempt,
    required this.secondsLeft,
  });

  final int attempt;

  /// Secondes avant de pouvoir réessayer.
  final int secondsLeft;

  @override
  List<Object?> get props => [...super.props, attempt, secondsLeft];
}

/// Défi réussi : « Lieu découvert ! » avec la photo, la lettre et les points.
///
/// [progress] compte déjà l'étape comme réussie.
final class GameStepDiscovered extends GameInProgress {
  const GameStepDiscovered({
    required super.adventure,
    required super.progress,
    required super.step,
    required this.attempt,
    required this.pointsEarned,
    required this.hintsUsed,
  });

  final int attempt;

  /// Points gagnés à cette étape (100 − 20 par indice).
  final int pointsEarned;

  /// Indices utilisés à cette étape.
  final int hintsUsed;

  /// Vrai si c'était la dernière étape de l'aventure.
  bool get isLastStep => progress.isFinished(adventure);

  @override
  List<Object?> get props => [...super.props, attempt, pointsEarned, hintsUsed];
}

/// Toutes les étapes sont réussies : direction l'écran du trésor.
final class GameFinished extends GameState {
  const GameFinished(this.result);

  final GameResult result;

  @override
  List<Object?> get props => [result];
}

/// Erreur : aventure introuvable, GPS refusé ou éteint…
final class GameError extends GameState {
  const GameError(this.message);

  /// Message en français, affichable au joueur.
  final String message;

  @override
  List<Object?> get props => [message];
}
