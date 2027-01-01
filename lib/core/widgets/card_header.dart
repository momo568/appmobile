import 'package:flutter/material.dart';

import '../l10n/translations.dart';

/// Titre d'une carte, comme dans les maquettes : une icône et un texte
/// en majuscules, de la couleur principale (ex. « À PROPOS DE SBEÏTLA »).
class CardHeader extends StatelessWidget {
  const CardHeader({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      header: true,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                letterSpacing: context.capsSpacing(0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
