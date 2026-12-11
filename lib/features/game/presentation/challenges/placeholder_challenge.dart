import 'package:flutter/material.dart';

import '../../../adventures/domain/entities/challenge.dart';
import '../../../adventures/presentation/step_type_ui.dart';

/// Défi provisoire, en attendant le vrai widget de ce type.
///
/// Il respecte le contrat commun des défis : deux boutons permettent
/// de tester tout le jeu (réussir, ou rater pour déclencher l'attente).
class PlaceholderChallenge extends StatelessWidget {
  const PlaceholderChallenge({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  /// N'importe quel défi : on n'utilise que son type (icône, libellé).
  final Challenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          challenge.type.icon,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
          semanticLabel: challenge.type.label,
        ),
        const SizedBox(height: 16),
        Text(
          'Défi « ${challenge.type.label} »',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'Ce défi arrive bientôt. En attendant, choisis le résultat :',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onSolved,
          icon: const Icon(Icons.check),
          label: const Text('Valider'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onFailed,
          icon: const Icon(Icons.close),
          label: const Text('Simuler une erreur'),
        ),
      ],
    );
  }
}
