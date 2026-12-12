import 'package:equatable/equatable.dart';

import '../../game/domain/game_result.dart';
import 'game_badge.dart';

/// Tout ce que l'écran Profil affiche, calculé à partir des parties
/// terminées. Les calculs sont ici (domain), jamais dans un widget.
final class ProfileStats extends Equatable {
  const ProfileStats._({
    required this.history,
    required this.bestScores,
    required this.letters,
    required this.earnedBadges,
  });

  /// Calcule les statistiques à partir des parties [results]
  /// (dans n'importe quel ordre).
  factory ProfileStats.fromResults(List<GameResult> results) {
    // Historique : de la partie la plus récente à la plus ancienne.
    final history = [...results]
      ..sort((a, b) => b.finishedAt.compareTo(a.finishedAt));

    // Pour chaque aventure : la meilleure partie et celle qui a le plus
    // de lettres.
    final best = <String, GameResult>{};
    final mostLetters = <String, GameResult>{};
    for (final result in history) {
      final id = result.adventureId;
      final currentBest = best[id];
      if (currentBest == null || _isBetter(result, currentBest)) {
        best[id] = result;
      }
      final currentLetters = mostLetters[id];
      if (currentLetters == null ||
          result.letters.length > currentLetters.letters.length) {
        mostLetters[id] = result;
      }
    }

    return ProfileStats._(
      history: history,
      bestScores: best.values.toList()
        ..sort((a, b) => b.score.compareTo(a.score)),
      letters: mostLetters.values
          .where((result) => result.letters.isNotEmpty)
          .toList(),
      earnedBadges: {
        for (final badge in GameBadge.values)
          if (badge.isEarnedBy(results)) badge,
      },
    );
  }

  /// Toutes les parties terminées, de la plus récente à la plus ancienne.
  final List<GameResult> history;

  /// La meilleure partie de chaque aventure, du meilleur score au moins bon.
  final List<GameResult> bestScores;

  /// Pour chaque aventure, la partie qui a trouvé le plus de lettres.
  final List<GameResult> letters;

  /// Les badges gagnés.
  final Set<GameBadge> earnedBadges;

  /// Nombre d'aventures différentes terminées.
  int get adventuresFinished => bestScores.length;

  /// Meilleur score toutes aventures confondues (0 sans partie).
  int get bestScore => bestScores.isEmpty ? 0 : bestScores.first.score;

  /// Temps de jeu cumulé de toutes les parties.
  Duration get totalTime =>
      history.fold(Duration.zero, (total, result) => total + result.duration);

  /// Meilleur score d'abord ; à score égal, le temps le plus court.
  static bool _isBetter(GameResult candidate, GameResult current) {
    if (candidate.score != current.score) {
      return candidate.score > current.score;
    }
    return candidate.duration < current.duration;
  }

  @override
  List<Object?> get props => [history, bestScores, letters, earnedBadges];
}
