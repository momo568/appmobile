import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';

/// Barre de progression des étapes : un segment par étape.
///
/// Animation **implicite** : chaque segment est un `AnimatedContainer`.
/// Quand on change d'étape, la largeur et la couleur changent en douceur,
/// sans `AnimationController`.
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({
    super.key,
    required this.stepCount,
    required this.currentIndex,
  });

  final int stepCount;

  /// Index de l'étape en cours (0 pour la première).
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final gold = context.kenzColors.gold;
    return Semantics(
      label: context.tr('Étape {n} sur {total}', {
        'n': currentIndex + 1,
        'total': stepCount,
      }),
      excludeSemantics: true,
      child: Row(
        children: [
          for (var index = 0; index < stepCount; index++)
            Expanded(
              // L'étape en cours est deux fois plus large que les autres.
              flex: index == currentIndex ? 2 : 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: index < currentIndex
                      ? colorScheme.primary
                      : index == currentIndex
                      ? gold
                      : colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
