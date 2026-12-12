import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/domain/puzzle_board.dart';
import 'package:kenz/features/game/presentation/challenges/puzzle_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  group('PuzzleChallengeView', () {
    // Étape 4 de Sbeitla : la mosaïque des thermes, en 3 × 3.
    const mosaic = PuzzleChallenge(
      image: 'images/sbeitla/mosaique.jpg',
      grid: 3,
    );
    const seed = 3;
    late ChallengeCalls calls;
    // Le même mélange que celui du widget (même graine).
    late PuzzleBoard board;

    setUp(() {
      calls = ChallengeCalls();
      board = PuzzleBoard.shuffled(3, Random(seed));
    });

    Future<void> pumpPuzzle(WidgetTester tester) {
      return tester.pumpWidget(
        wrapChallenge(
          PuzzleChallengeView(
            challenge: mosaic,
            onSolved: () => calls.solved++,
            onFailed: () => calls.failed++,
            random: Random(seed),
          ),
        ),
      );
    }

    Finder slot(int index) => find.byKey(PuzzleChallengeView.slotKey(index));

    /// Touche la case [a], puis la case [b] : leurs pièces s'échangent.
    Future<void> tapSwap(WidgetTester tester, int a, int b) async {
      await tester.tap(slot(a));
      await tester.pump();
      await tester.tap(slot(b));
      await tester.pump();
    }

    testWidgets('le puzzle commence mélangé', (tester) async {
      await pumpPuzzle(tester);

      expect(
        find.text('${board.piecesInPlace} pièces sur 9 à leur place'),
        findsOneWidget,
      );
      expect(board.isSolved, isFalse);
    });

    testWidgets('toucher deux pièces les échange', (tester) async {
      // Arrange : préparer
      await pumpPuzzle(tester);
      // La case où se trouve la pièce n° 1 (index 0).
      final from = board.pieces.indexOf(0);

      // Act : agir, une seule action
      await tapSwap(tester, from, 0);

      // Assert : vérifier
      expect(
        find.bySemanticsLabel('Pièce 1, case 1, bien placée'),
        findsOneWidget,
      );
    });

    testWidgets('glisser une pièce sur une autre les échange', (tester) async {
      // Arrange : préparer
      await pumpPuzzle(tester);
      final from = board.pieces.indexOf(0);

      // Act : agir, une seule action
      await tester.dragFrom(
        tester.getCenter(slot(from)),
        tester.getCenter(slot(0)) - tester.getCenter(slot(from)),
      );
      await tester.pumpAndSettle();

      // Assert : vérifier
      expect(
        find.bySemanticsLabel('Pièce 1, case 1, bien placée'),
        findsOneWidget,
      );
    });

    testWidgets('remettre toutes les pièces en place appelle onSolved', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpPuzzle(tester);

      // Act : agir (on place les pièces une par une)
      var current = board;
      for (var i = 0; i < 9; i++) {
        final from = current.pieces.indexOf(i);
        if (from == i) continue;
        await tapSwap(tester, from, i);
        current = current.swap(from, i);
      }

      // Assert : vérifier
      expect(calls.solved, 1);
      expect(calls.failed, 0);
      expect(find.text('9 pièces sur 9 à leur place'), findsOneWidget);
      expect(find.text('Bonne réponse !'), findsOneWidget);
    });

    testWidgets('chaque pièce mesure au moins 48 dp', (tester) async {
      await pumpPuzzle(tester);

      for (var i = 0; i < 9; i++) {
        final size = tester.getSize(slot(i));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });
  });
}
