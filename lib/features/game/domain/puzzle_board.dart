import 'dart:math';

import 'package:equatable/equatable.dart';

/// Plateau du défi `puzzle` : `grid × grid` cases, une pièce par case.
///
/// Les pièces et les cases sont numérotées de 0 à `grid² − 1`, de gauche
/// à droite puis de haut en bas. `pieces[case]` = la pièce posée sur
/// cette case. Le puzzle est résolu quand chaque pièce est sur la case
/// de même numéro.
///
/// Immuable : [swap] renvoie un **nouveau** plateau (comme un état de Cubit).
class PuzzleBoard extends Equatable {
  const PuzzleBoard({required this.grid, required this.pieces});

  /// Plateau résolu : la pièce 0 sur la case 0, la 1 sur la 1…
  PuzzleBoard.solved(this.grid)
    : pieces = List.unmodifiable(List.generate(grid * grid, (i) => i));

  /// Plateau mélangé, **jamais** déjà résolu.
  ///
  /// [random] : un `Random(graine)` dans les tests, pour un mélange connu.
  factory PuzzleBoard.shuffled(int grid, [Random? random]) {
    final pieces = List.generate(grid * grid, (i) => i);
    // Une seule pièce : rien à mélanger.
    if (pieces.length < 2) return PuzzleBoard(grid: grid, pieces: pieces);
    do {
      pieces.shuffle(random);
    } while (_inPlace(pieces));
    return PuzzleBoard(grid: grid, pieces: List.unmodifiable(pieces));
  }

  /// Nombre de pièces par côté (3 → 9 pièces).
  final int grid;

  /// `pieces[case]` = numéro de la pièce posée sur la case.
  final List<int> pieces;

  /// Vrai quand toutes les pièces sont à leur place.
  bool get isSolved => _inPlace(pieces);

  /// Nombre de pièces déjà à leur place (pour le lecteur d'écran).
  int get piecesInPlace {
    var count = 0;
    for (var i = 0; i < pieces.length; i++) {
      if (pieces[i] == i) count++;
    }
    return count;
  }

  /// Échange les pièces des cases [a] et [b] (glisser une pièce sur une autre).
  PuzzleBoard swap(int a, int b) {
    final next = [...pieces];
    final piece = next[a];
    next[a] = next[b];
    next[b] = piece;
    return PuzzleBoard(grid: grid, pieces: List.unmodifiable(next));
  }

  static bool _inPlace(List<int> pieces) {
    for (var i = 0; i < pieces.length; i++) {
      if (pieces[i] != i) return false;
    }
    return true;
  }

  @override
  List<Object?> get props => [grid, pieces];
}
