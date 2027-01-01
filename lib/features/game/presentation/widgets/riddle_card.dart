import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';

/// Carte « ÉNIGME » : le texte qui fait deviner le prochain lieu.
class RiddleCard extends StatelessWidget {
  const RiddleCard({super.key, required this.riddle});

  final String riddle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        // Le trait vert au début de la ligne, comme sur la maquette
        // (à gauche en français, à droite en arabe).
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: colorScheme.primary, width: 6),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Row(
                  children: [
                    Icon(Icons.auto_stories, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      context.tr('ÉNIGME'),
                      style: textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: context.capsSpacing(1),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(riddle, style: textTheme.titleMedium?.copyWith(height: 1.4)),
            ],
          ),
        ),
      ),
    );
  }
}
