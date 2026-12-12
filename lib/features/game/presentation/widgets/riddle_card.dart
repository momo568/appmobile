import 'package:flutter/material.dart';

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
        // Le trait vert à gauche, comme sur la maquette.
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: colorScheme.primary, width: 6),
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
                      'ÉNIGME',
                      style: textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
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
