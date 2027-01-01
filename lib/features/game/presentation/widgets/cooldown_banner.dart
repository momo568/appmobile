import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../cubit/game_cubit.dart';

/// Bandeau d'attente après une mauvaise réponse (règle 5).
class CooldownBanner extends StatelessWidget {
  const CooldownBanner({super.key, required this.secondsLeft});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final total = GameCubit.cooldown.inSeconds;
    return Semantics(
      liveRegion: true,
      label: context.tr('Mauvaise réponse. Réessaie dans {n} secondes.', {
        'n': secondsLeft,
      }),
      excludeSemantics: true,
      child: Card(
        color: colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.hourglass_top,
                    color: colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr('Mauvaise réponse. Réessaie dans {n} s.', {
                        'n': secondsLeft,
                      }),
                      style: TextStyle(
                        color: colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: secondsLeft / total,
                color: colorScheme.error,
                backgroundColor: colorScheme.surface,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
