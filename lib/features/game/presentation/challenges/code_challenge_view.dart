import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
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
      label: context.tr('Code secret'),
      hint: context.tr('Code de {n} lettres', {'n': challenge.length}),
      capitalization: TextCapitalization.characters,
      accepts: challenge.accepts,
      onSolved: onSolved,
      onFailed: onFailed,
    );
  }
}
