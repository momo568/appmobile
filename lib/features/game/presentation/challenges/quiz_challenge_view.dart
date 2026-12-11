import 'package:flutter/material.dart';

import '../../../adventures/domain/entities/challenge.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_status.dart';
import 'widgets/choice_tile.dart';

/// Défi `quiz` : toucher la bonne réponse parmi plusieurs choix.
///
/// La question est l'énigme de l'étape, affichée au-dessus par l'écran du
/// défi. Ce widget n'affiche que les choix.
///
/// Après une réponse, les choix sont bloqués : c'est le jeu qui décide de la
/// suite (passer à l'étape suivante, ou attendre 30 s après une erreur).
class QuizChallengeView extends StatefulWidget {
  const QuizChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  final QuizChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  @override
  State<QuizChallengeView> createState() => _QuizChallengeViewState();
}

class _QuizChallengeViewState extends State<QuizChallengeView> {
  /// Index du choix touché, `null` tant que le joueur n'a pas répondu.
  int? _picked;

  void _pick(int index) {
    final correct = widget.challenge.accepts(index);
    setState(() => _picked = index);
    if (correct) {
      widget.onSolved();
    } else {
      widget.onFailed();
    }
  }

  /// Couleur de chaque choix : seul le choix touché change de couleur.
  AnswerStatus _statusOf(int index) {
    if (_picked != index) return AnswerStatus.pending;
    return widget.challenge.accepts(index)
        ? AnswerStatus.correct
        : AnswerStatus.wrong;
  }

  @override
  Widget build(BuildContext context) {
    final choices = widget.challenge.choices;
    final picked = _picked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < choices.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          ChoiceTile(
            // A, B, C, D…
            badge: Text(String.fromCharCode(65 + i)),
            label: choices[i],
            status: _statusOf(i),
            onTap: picked == null ? () => _pick(i) : null,
          ),
        ],
        AnswerFeedback(
          status: picked == null ? AnswerStatus.pending : _statusOf(picked),
        ),
      ],
    );
  }
}
