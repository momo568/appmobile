import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/score_calculator.dart';

/// Les indices déjà révélés pour l'étape (−20 points chacun).
class HintsCard extends StatelessWidget {
  const HintsCard({super.key, required this.hints});

  final List<String> hints;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, hint) in hints.indexed)
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb,
                      size: 20,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('Indice {n} : {hint}', {
                          'n': index + 1,
                          'hint': hint,
                        }),
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              context.tr('Chaque indice coûte {n} points.', {
                'n': ScoreCalculator.hintCost,
              }),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onSecondaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}
