import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';

/// « CODE DU TRÉSOR » : les lettres gagnées, puis des cases vides.
///
/// La prochaine case à gagner montre un « ? » doré.
class TreasureCodeRow extends StatelessWidget {
  const TreasureCodeRow({
    super.key,
    required this.letters,
    required this.letterCount,
  });

  /// Lettres déjà gagnées, dans l'ordre.
  final List<String> letters;

  /// Nombre total de lettres du code.
  final int letterCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label:
          [
            context,
            .tr,
            (
              'Code du trésor : {n} lettres sur {total}',
              {'n': letters.length, 'total': letterCount},
            ),
            if (letters.isNotEmpty) letters.join(' '),
          ].join(', '),
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: 84,
            child: Text(
              context.tr('CODE DU TRÉSOR'),
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: context.capsSpacing(1),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              // Le code se lit de gauche à droite, même en arabe.
              textDirection: TextDirection.ltr,
              children: [
                for (var index = 0; index < letterCount; index++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: AspectRatio(
                        aspectRatio: 0.85,
                        child: _LetterTile(
                          letter: index < letters.length
                              ? letters[index]
                              : null,
                          isNext: index == letters.length,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter, required this.isNext});

  final String? letter;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.kenzColors;
    final outline = Theme.of(context).colorScheme.outlineVariant;
    final letter = this.letter;
    final won = letter != null;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: won ? colors.gold : null,
        borderRadius: BorderRadius.circular(8),
        border: won
            ? null
            : Border.all(color: isNext ? colors.gold : outline, width: 1.5),
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            letter ?? (isNext ? '?' : ''),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: won ? KenzColors.onGold : colors.gold,
            ),
          ),
        ),
      ),
    );
  }
}
