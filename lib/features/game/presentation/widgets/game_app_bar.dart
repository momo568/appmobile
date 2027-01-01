import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/torch_button.dart';
import 'score_chip.dart';

/// Barre du haut de l'écran de jeu : ✕, titre, sous-titre, lampe torche
/// et score.
class GameAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GameAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onClose,
    this.score,
  });

  final String title;
  final String subtitle;

  /// Le ✕ : quitter l'aventure (avec confirmation).
  final VoidCallback onClose;

  /// Score affiché à droite (`null` : pas de pastille).
  final int? score;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final score = this.score;
    final textTheme = Theme.of(context).textTheme;
    return AppBar(
      toolbarHeight: 64,
      leading: IconButton(
        tooltip: context.tr("Quitter l'aventure"),
        icon: const Icon(Icons.close),
        onPressed: onClose,
      ),
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Le titre rétrécit au lieu d'être coupé quand le score est long.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium,
          ),
        ],
      ),
      actions: [
        // Bonus : la lampe torche, pour jouer le soir sur le site.
        const TorchButton(),
        if (score != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: ScoreChip(score: score),
          ),
      ],
    );
  }
}
