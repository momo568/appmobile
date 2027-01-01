import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';
import '../../../adventures/domain/entities/challenge.dart';
import 'widgets/answer_input_view.dart';

/// Défi `anagram` : remettre les lettres mélangées dans l'ordre.
class AnagramChallengeView extends StatelessWidget {
  const AnagramChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  final AnagramChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) {
    final letters = challenge.scrambled.toUpperCase().split('');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Les lettres mélangées, comme des tuiles de jeu de lettres.
        Semantics(
          label: context.tr('Lettres mélangées : {letters}', {
            'letters': letters.join(', '),
          }),
          excludeSemantics: true,
          child: Wrap(
            alignment: WrapAlignment.center,
            textDirection: TextDirection.ltr,
            // 8 lettres de 36 dp et 7 espaces de 4 dp = 316 dp : le mot
            // tient sur une ligne, même sur un téléphone de 360 dp.
            spacing: 4,
            runSpacing: 8,
            children: [for (final letter in letters) _LetterTile(letter)],
          ),
        ),
        const SizedBox(height: 20),
        AnswerInputView(
          label: context.tr('Le mot remis en ordre'),
          hint: context.tr('{n} lettres', {'n': letters.length}),
          capitalization: TextCapitalization.characters,
          accepts: challenge.accepts,
          onSolved: onSolved,
          onFailed: onFailed,
        ),
      ],
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) {
    final gold = context.kenzColors;
    return Container(
      width: 36,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gold.goldContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: gold.gold, width: 1.5),
      ),
      child: Text(
        letter,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: gold.onGoldContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
