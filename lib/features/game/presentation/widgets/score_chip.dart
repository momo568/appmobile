import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';

/// Pastille dorée « ★ 300 pts » en haut de l'écran de jeu.
class ScoreChip extends StatelessWidget {
  const ScoreChip({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final colors = context.kenzColors;
    return Semantics(
      label: context.tr('Score : {n} points', {'n': score}),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: colors.goldContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, size: 20, color: colors.gold),
            const SizedBox(width: 4),
            Text(
              context.tr('{n} pts', {'n': score}),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: colors.onGoldContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
