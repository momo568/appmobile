import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/profile/domain/game_badge.dart';
import 'package:kenz/features/profile/domain/profile_stats.dart';

import '../../helpers/profile_fixtures.dart';

void main() {
  // Arrange commun : 2 parties de Sbeitla et 1 du Bardo.
  final firstTry = result(
    score: 900,
    letters: const ['S', 'U'],
    solvedSteps: 2,
    finishedAt: DateTime(2026, 12, 1),
  );
  final secondTry = result(
    score: 1200,
    duration: const Duration(minutes: 50),
    hintsUsed: 0,
    finishedAt: DateTime(2026, 12, 5),
  );
  final bardo = result(
    adventureId: 'bardo',
    title: 'Les mosaïques du Bardo',
    score: 500,
    letters: const [],
    duration: const Duration(minutes: 30),
    finishedAt: DateTime(2026, 12, 8),
  );

  test('historique : de la plus récente à la plus ancienne', () {
    // Act
    final stats = ProfileStats.fromResults([firstTry, bardo, secondTry]);

    // Assert
    expect(stats.history, [bardo, secondTry, firstTry]);
  });

  test('meilleurs scores : une ligne par aventure, la meilleure partie', () {
    // Act
    final stats = ProfileStats.fromResults([firstTry, secondTry, bardo]);

    // Assert
    expect(stats.bestScores, [secondTry, bardo]);
    expect(stats.bestScore, 1200);
    expect(stats.adventuresFinished, 2);
  });

  test('à score égal, la partie la plus rapide est la meilleure', () {
    // Arrange
    final slow = result(score: 800, duration: const Duration(hours: 2));
    final fast = result(score: 800, duration: const Duration(hours: 1));

    // Act
    final stats = ProfileStats.fromResults([slow, fast]);

    // Assert
    expect(stats.bestScores, [fast]);
  });

  test('lettres : la partie qui en a le plus, sans aventure vide', () {
    // Act
    final stats = ProfileStats.fromResults([firstTry, secondTry, bardo]);

    // Assert : Sbeitla avec S U F (le Bardo n'a aucune lettre).
    expect(stats.letters, [secondTry]);
  });

  test('temps de jeu cumulé et badges gagnés', () {
    // Act
    final stats = ProfileStats.fromResults([firstTry, secondTry, bardo]);

    // Assert : 2 h + 50 min + 30 min.
    expect(stats.totalTime, const Duration(hours: 3, minutes: 20));
    expect(stats.earnedBadges, {
      GameBadge.firstTreasure,
      GameBadge.explorer,
      GameBadge.noHint,
      GameBadge.fast,
    });
  });
}
