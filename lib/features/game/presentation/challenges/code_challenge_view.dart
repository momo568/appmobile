import 'package:flutter/material.dart';

import '../../../adventures/domain/entities/challenge.dart';
import 'widgets/answer_input_view.dart';

/// Défi `code` : entrer le code secret formé par les lettres gagnées.
class CodeChallengeView extends StatelessWidget {
  const CodeChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  final CodeChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) {
    return AnswerInputView(
      label: 'Code secret',
      hint: 'Code de ${challenge.length} lettres',
      capitalization: TextCapitalization.characters,
      accepts: challenge.accepts,
      onSolved: onSolved,
      onFailed: onFailed,
    );
  }
}
