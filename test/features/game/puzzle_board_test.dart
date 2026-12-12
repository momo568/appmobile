import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/game/domain/puzzle_board.dart';

void main() {
  group('PuzzleBoard', () {
    late Random random;

    setUp(() => random = Random(7));

    test('un plateau résolu a chaque pièce à sa place', () {
      final board = PuzzleBoard.solved(3);

      expect(board.isSolved, isTrue);
      expect(board.piecesInPlace, 9);
    });

    test('un plateau mélangé de 3 × 3 contient les 9 pièces', () {
      // Act : agir, une seule action
      final board = PuzzleBoard.shuffled(3, random);

      // Assert : vérifier
      expect(board.pieces, hasLength(9));
      expect(board.pieces.toSet(), {0, 1, 2, 3, 4, 5, 6, 7, 8});
    });

    test('un plateau mélangé n’est jamais déjà résolu', () {
      // 2 × 2 : peu de pièces, le risque de tomber sur la solution est réel.
      for (var i = 0; i < 50; i++) {
        expect(PuzzleBoard.shuffled(2, random).isSolved, isFalse);
      }
    });

    test('échanger deux pièces les met chacune à la place de l’autre', () {
      // Arrange : préparer
      final board = PuzzleBoard.solved(2);

      // Act : agir, une seule action
      final swapped = board.swap(0, 3);

      // Assert : vérifier
      expect(swapped.pieces, [3, 1, 2, 0]);
      expect(swapped.isSolved, isFalse);
    });

    test('remettre les deux dernières pièces en place résout le puzzle', () {
      // Arrange : préparer
      const board = PuzzleBoard(grid: 2, pieces: [0, 1, 3, 2]);

      // Act : agir, une seule action
      final solved = board.swap(2, 3);

      // Assert : vérifier
      expect(solved.isSolved, isTrue);
    });

    test('swap ne modifie pas l’ancien plateau (objet immuable)', () {
      // Arrange : préparer
      final board = PuzzleBoard.solved(2);

      // Act : agir, une seule action
      board.swap(0, 1);

      // Assert : vérifier
      expect(board.isSolved, isTrue);
    });

    test('piecesInPlace compte les pièces bien placées', () {
      const board = PuzzleBoard(grid: 2, pieces: [0, 2, 1, 3]);

      expect(board.piecesInPlace, 2);
    });
  });
}
