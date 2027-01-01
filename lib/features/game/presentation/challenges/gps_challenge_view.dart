import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../adventures/domain/entities/challenge.dart';

/// Défi `gps` : arriver à moins de 30 m du lieu suffit.
///
/// Le GameCubit a déjà vérifié la distance avant d'ouvrir ce défi :
/// ici, on félicite le joueur et il valide l'étape.
class GpsChallengeView extends StatelessWidget {
  const GpsChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  /// Le défi GPS n'a pas de champ : l'arrivée sur le lieu suffit.
  final GpsChallenge challenge;
  final VoidCallback onSolved;

  /// Jamais appelé : on ne peut pas rater une arrivée GPS.
  /// Gardé pour respecter le contrat commun des défis.
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.where_to_vote,
          size: 72,
          color: colorScheme.primary,
          semanticLabel: context.tr('Lieu atteint'),
        ),
        const SizedBox(height: 16),
        Text(
          context.tr('Bravo, tu es arrivé !'),
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          context.tr(
            'Tu es à moins de 30 m du lieu : cette étape est réussie.',
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onSolved,
          icon: const Icon(Icons.check),
          label: Text(context.tr("Valider l'étape")),
        ),
      ],
    );
  }
}
