import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../domain/puzzle_board.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_status.dart';

/// Défi `puzzle` : remettre les `grid × grid` pièces d'une image en place.
///
/// - **Glisser-déposer** : on glisse une pièce (`Draggable`) sur une autre
///   (`DragTarget`) pour les échanger.
/// - **Toucher** (plus simple, et utilisable avec un lecteur d'écran) :
///   on touche une pièce, puis une autre, pour les échanger.
///
/// Le plateau ([PuzzleBoard]) est dans le domain : il sait échanger deux
/// pièces et dire si le puzzle est résolu. Ce défi ne peut pas être raté :
/// `onFailed` n'est jamais appelé.
class PuzzleChallengeView extends StatefulWidget {
  const PuzzleChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    this.random,
  });

  final PuzzleChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  /// Pour mélanger : un `Random(graine)` dans les tests (mélange connu).
  final Random? random;

  /// Clé de la case [slot] (pour les tests).
  static Key slotKey(int slot) => ValueKey('puzzle-slot-$slot');

  @override
  State<PuzzleChallengeView> createState() => _PuzzleChallengeViewState();
}

class _PuzzleChallengeViewState extends State<PuzzleChallengeView> {
  late PuzzleBoard _board = PuzzleBoard.shuffled(
    widget.challenge.grid,
    widget.random,
  );

  /// Case touchée en premier (mode « toucher deux pièces »).
  int? _selected;

  void _swap(int a, int b) {
    if (a == b || _board.isSolved) return;
    setState(() {
      _board = _board.swap(a, b);
      _selected = null;
    });
    if (_board.isSolved) widget.onSolved();
  }

  void _tapSlot(int slot) {
    final selected = _selected;
    if (selected == null) {
      setState(() => _selected = slot);
    } else if (selected == slot) {
      // Toucher deux fois la même pièce : on la désélectionne.
      setState(() => _selected = null);
    } else {
      _swap(selected, slot);
    }
  }

  @override
  Widget build(BuildContext context) {
    final grid = widget.challenge.grid;
    final total = grid * grid;
    final solved = _board.isSolved;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(
            'Glisse une pièce sur une autre pour les échanger, '
            'ou touche deux pièces l’une après l’autre.',
          ),
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: AspectRatio(
              aspectRatio: 1,
              child: IgnorePointer(
                // Puzzle résolu : les pièces ne bougent plus.
                ignoring: solved,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = constraints.maxWidth / grid;
                    return Column(
                      children: [
                        for (var row = 0; row < grid; row++)
                          Row(
                            // Une image ne se retourne pas en arabe.
                            textDirection: TextDirection.ltr,
                            children: [
                              for (var col = 0; col < grid; col++)
                                _slot(row * grid + col, size),
                            ],
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            context.tr('{n} pièces sur {total} à leur place', {
              'n': _board.piecesInPlace,
              'total': total,
            }),
            style: textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
        ),
        AnswerFeedback(
          status: solved ? AnswerStatus.correct : AnswerStatus.pending,
        ),
      ],
    );
  }

  /// Une case : on peut y déposer une pièce, et glisser la sienne.
  Widget _slot(int slot, double size) {
    final piece = _board.pieces[slot];
    final inPlace = piece == slot;
    final image = _PuzzlePiece(
      image: widget.challenge.image,
      grid: widget.challenge.grid,
      piece: piece,
      size: size,
    );

    return DragTarget<int>(
      // On accepte une pièce venue d'une **autre** case.
      onWillAcceptWithDetails: (details) => details.data != slot,
      onAcceptWithDetails: (details) => _swap(details.data, slot),
      builder: (context, candidates, rejected) {
        final highlighted = _selected == slot || candidates.isNotEmpty;
        return Semantics(
          key: PuzzleChallengeView.slotKey(slot),
          container: true,
          button: true,
          selected: _selected == slot,
          label: context.tr(
            inPlace
                ? 'Pièce {piece}, case {slot}, bien placée'
                : 'Pièce {piece}, case {slot}',
            {'piece': piece + 1, 'slot': slot + 1},
          ),
          onTap: () => _tapSlot(slot),
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => _tapSlot(slot),
            child: Draggable<int>(
              data: slot,
              maxSimultaneousDrags: 1,
              // Ce qui suit le doigt pendant le glisser.
              feedback: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                clipBehavior: Clip.antiAlias,
                child: image,
              ),
              childWhenDragging: Opacity(opacity: 0.3, child: image),
              child: _Frame(highlighted: highlighted, child: image),
            ),
          ),
        );
      },
    );
  }
}

/// Bordure d'une case : épaisse et colorée quand la case est choisie.
///
/// Animation **implicite** : `AnimatedContainer` change la bordure en douceur.
class _Frame extends StatelessWidget {
  const _Frame({required this.highlighted, required this.child});

  final bool highlighted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: highlighted ? scheme.tertiary : scheme.surface,
          width: highlighted ? 4 : 1,
        ),
      ),
      child: child,
    );
  }
}

/// Une pièce : le morceau ([piece]) de l'image qui lui correspond.
///
/// L'image entière (`grid × size` de côté) est décalée dans un cadre de
/// `size` de côté, puis coupée (`ClipRect`) : seul son morceau reste visible.
class _PuzzlePiece extends StatelessWidget {
  const _PuzzlePiece({
    required this.image,
    required this.grid,
    required this.piece,
    required this.size,
  });

  final String image;
  final int grid;
  final int piece;
  final double size;

  @override
  Widget build(BuildContext context) {
    final row = piece ~/ grid;
    final col = piece % grid;
    final full = size * grid;
    // De -1 (première colonne) à 1 (dernière colonne).
    double align(int index) => grid < 2 ? 0 : -1 + 2 * index / (grid - 1);

    return SizedBox(
      width: size,
      height: size,
      child: ClipRect(
        child: OverflowBox(
          minWidth: full,
          maxWidth: full,
          minHeight: full,
          maxHeight: full,
          alignment: Alignment(align(col), align(row)),
          child: Image.asset(
            'assets/$image',
            width: full,
            height: full,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
