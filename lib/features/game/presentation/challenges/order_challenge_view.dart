import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../domain/order_rules.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_status.dart';

/// Défi `order` : remettre une liste mélangée dans le bon ordre.
///
/// `ReorderableListView` : on glisse une ligne par sa poignée (≡) pour la
/// déplacer. Avec un lecteur d'écran, chaque ligne propose aussi les
/// actions « monter » et « descendre » (ajoutées par Flutter).
///
/// Le bouton « Vérifier l'ordre » compare la liste à la bonne réponse
/// avec la règle du domain ([OrderChallengeRules.accepts]).
class OrderChallengeView extends StatefulWidget {
  const OrderChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    this.random,
  });

  final OrderChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  /// Pour mélanger : un `Random(graine)` dans les tests (mélange connu).
  final Random? random;

  /// Clé de la poignée de la ligne [label] (pour les tests).
  static Key handleKey(String label) => ValueKey('drag-handle-$label');

  @override
  State<OrderChallengeView> createState() => _OrderChallengeViewState();
}

class _OrderChallengeViewState extends State<OrderChallengeView> {
  late List<String> _items = widget.challenge.shuffled(widget.random);
  AnswerStatus _status = AnswerStatus.pending;

  bool get _answered => _status != AnswerStatus.pending;

  /// La ligne [oldIndex] a été glissée à la position [newIndex].
  void _move(int oldIndex, int newIndex) {
    setState(() {
      final items = [..._items];
      final item = items.removeAt(oldIndex);
      items.insert(newIndex, item);
      _items = items;
    });
  }

  void _check() {
    final correct = widget.challenge.accepts(_items);
    setState(() {
      _status = correct ? AnswerStatus.correct : AnswerStatus.wrong;
    });
    if (correct) {
      widget.onSolved();
    } else {
      widget.onFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(
            'Glisse les lignes par leur poignée pour les remettre dans '
            'l’ordre, du plus ancien au plus récent.',
          ),
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        // Après la réponse, la liste ne bouge plus.
        IgnorePointer(
          ignoring: _answered,
          child: ReorderableListView(
            // La liste est dans l'écran du défi, qui défile déjà.
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            // Nos propres poignées (plus grandes, 48 dp).
            buildDefaultDragHandles: false,
            onReorderItem: _move,
            children: [
              for (var i = 0; i < _items.length; i++)
                _OrderTile(
                  key: ValueKey(_items[i]),
                  index: i,
                  label: _items[i],
                  status: _status,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: _answered ? null : _check,
          icon: const Icon(Icons.check),
          label: Text(context.tr('Vérifier l’ordre')),
        ),
        AnswerFeedback(
          status: _status,
          wrongMessage: context.tr('Ce n’est pas le bon ordre…'),
        ),
      ],
    );
  }
}

/// Une ligne de la liste : numéro, texte et poignée pour la déplacer.
///
/// Animation **implicite** : la couleur passe au vert (ou au rouge)
/// après « Vérifier l'ordre ».
class _OrderTile extends StatelessWidget {
  const _OrderTile({
    super.key,
    required this.index,
    required this.label,
    required this.status,
  });

  final int index;
  final String label;
  final AnswerStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = status.colors(Theme.of(context).colorScheme);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsetsDirectional.only(start: 14),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border, width: 1.5),
        ),
        child: Row(
          children: [
            Text(
              '${index + 1}',
              style: textTheme.titleMedium?.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: textTheme.bodyLarge?.copyWith(color: colors.foreground),
              ),
            ),
            // La poignée : une zone de 48 × 48 dp qui lance le glisser.
            ReorderableDragStartListener(
              index: index,
              child: Semantics(
                label: context.tr('Déplacer « {label} »', {'label': label}),
                child: SizedBox(
                  key: OrderChallengeView.handleKey(label),
                  width: 48,
                  height: 48,
                  // Fond transparent : toute la zone de 48 dp réagit au
                  // doigt, pas seulement le dessin de l'icône (24 dp).
                  child: ColoredBox(
                    color: Colors.transparent,
                    child: Icon(Icons.drag_handle, color: colors.foreground),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
