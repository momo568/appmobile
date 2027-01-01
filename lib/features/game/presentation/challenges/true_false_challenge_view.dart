import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../adventures/domain/entities/challenge.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_status.dart';
import 'widgets/choice_tile.dart';

/// Défi `trueFalse` : dire si l'affirmation est vraie ou fausse.
class TrueFalseChallengeView extends StatefulWidget {
  const TrueFalseChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  final TrueFalseChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  @override
  State<TrueFalseChallengeView> createState() => _TrueFalseChallengeViewState();
}

class _TrueFalseChallengeViewState extends State<TrueFalseChallengeView> {
  /// Réponse choisie, `null` tant que le joueur n'a pas répondu.
  bool? _picked;

  void _pick(bool choice) {
    setState(() => _picked = choice);
    if (widget.challenge.accepts(choice)) {
      widget.onSolved();
    } else {
      widget.onFailed();
    }
  }

  AnswerStatus _statusOf(bool choice) {
    if (_picked != choice) return AnswerStatus.pending;
    return widget.challenge.accepts(choice)
        ? AnswerStatus.correct
        : AnswerStatus.wrong;
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // L'affirmation, mise en avant comme une citation.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '« ${widget.challenge.statement} »',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: scheme.onSecondaryContainer,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final choice in [true, false]) ...[
          if (!choice) const SizedBox(height: 12),
          ChoiceTile(
            badge: Icon(choice ? Icons.thumb_up_alt : Icons.thumb_down_alt),
            label: choice ? context.tr('Vrai') : context.tr('Faux'),
            status: _statusOf(choice),
            onTap: picked == null ? () => _pick(choice) : null,
          ),
        ],
        AnswerFeedback(
          status: picked == null ? AnswerStatus.pending : _statusOf(picked),
        ),
      ],
    );
  }
}
