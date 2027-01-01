import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';
import '../../domain/entities/adventure.dart';
import '../adventure_formatters.dart';
import '../step_type_ui.dart';

/// Les pastilles « 2 h 30 », « 14 étapes » et « 8 lettres ».
class AdventureInfoChips extends StatelessWidget {
  const AdventureInfoChips({
    super.key,
    required this.adventure,
    this.showDifficulty = false,
  });

  final Adventure adventure;

  /// Sur la carte de la liste, la difficulté est déjà sur l'image.
  final bool showDifficulty;

  @override
  Widget build(BuildContext context) {
    final gold = context.kenzColors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (showDifficulty)
          InfoChip(
            icon: adventure.difficulty.icon,
            label: context.tr(adventure.difficulty.label),
          ),
        InfoChip(
          icon: Icons.schedule,
          label: context.minutes(adventure.durationMinutes),
        ),
        InfoChip(
          icon: Icons.flag_outlined,
          label: context.count(adventure.stepCount, 'étape', 'étapes'),
        ),
        if (adventure.letterCount > 0)
          InfoChip(
            icon: Icons.key,
            label: context.count(adventure.letterCount, 'lettre', 'lettres'),
            background: gold.goldContainer,
            foreground: gold.onGoldContainer,
          ),
      ],
    );
  }
}

/// Une pastille : une icône et un court texte.
class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.icon,
    required this.label,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String label;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textColor = foreground ?? colors.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background ?? colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: textColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: textColor, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge de difficulté posé sur l'image (« 🔥 Moyen »).
class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({super.key, required this.difficulty});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = switch (difficulty) {
      Difficulty.easy => colors.primary,
      Difficulty.medium => const Color(0xFFC2620B),
      Difficulty.hard => colors.error,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(difficulty.icon, size: 18, color: iconColor),
            const SizedBox(width: 4),
            Text(
              context.tr(difficulty.label),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne « 📍 Sbeitla · Kasserine ».
class AdventureLocation extends StatelessWidget {
  const AdventureLocation({super.key, required this.adventure});

  final Adventure adventure;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.location_on, size: 20, color: colors.primary),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '${adventure.city} · ${adventure.governorate}',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
