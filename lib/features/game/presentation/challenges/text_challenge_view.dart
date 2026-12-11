import 'package:flutter/material.dart';

import '../../../adventures/domain/entities/challenge.dart';
import 'widgets/answer_input_view.dart';

/// Défi `text` : taper la réponse à l'énigme.
/// Accents et majuscules ne comptent pas (« BYZANTIN » = « byzantin »).
class TextChallengeView extends StatelessWidget {
  const TextChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  final TextChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) {
    return AnswerInputView(
      label: 'Ta réponse',
      hint: 'Un mot suffit',
      accepts: challenge.accepts,
      onSolved: onSolved,
      onFailed: onFailed,
    );
  }
}
