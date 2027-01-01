import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';
import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';

/// « Lieu découvert ! » : la photo du lieu, la lettre et les points gagnés.
class StepDiscoveredView extends StatelessWidget {
  const StepDiscoveredView({super.key, required this.state});

  final GameStepDiscovered state;

  @override
  Widget build(BuildContext context) {
    final step = state.step;
    final photo = step.photo;
    final credit = step.photoCredit;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.asset(
                'assets/$photo',
                fit: BoxFit.cover,
                semanticLabel: context.tr('Photo : {name}', {
                  'name': step.name,
                }),
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: const Icon(Icons.account_balance, size: 64),
                ),
              ),
            ),
          ),
          if (credit != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.tr('Photo : {name}', {'name': credit}),
                style: textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
        ],
        Semantics(
          header: true,
          child: Text(step.name, style: textTheme.headlineSmall),
        ),
        const SizedBox(height: 16),
        _WinCard(state: state),
        const SizedBox(height: 24),
        FilledButton.icon(
          // Icône après le texte, comme sur la maquette.
          iconAlignment: IconAlignment.end,
          icon: Icon(state.isLastStep ? Icons.lock_open : Icons.arrow_forward),
          label: Text(
            state.isLastStep
                ? context.tr('Ouvrir le trésor')
                : context.tr('Continuer'),
          ),
          onPressed: () => context.read<GameCubit>().continueAfterDiscovery(),
        ),
      ],
    );
  }
}

/// Carte dorée : « Bravo ! Tu gagnes la lettre F · +100 points ».
class _WinCard extends StatelessWidget {
  const _WinCard({required this.state});

  final GameStepDiscovered state;

  String _hintsText(BuildContext context) => switch (state.hintsUsed) {
    0 => context.tr('aucun indice utilisé'),
    1 => context.tr('1 indice utilisé'),
    final count => context.tr('{n} indices utilisés', {'n': count}),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.kenzColors;
    final letter = state.step.letter;
    final title = letter == null
        ? context.tr('Bravo ! Étape réussie')
        : context.tr('Bravo ! Tu gagnes la lettre {letter}', {
            'letter': letter,
          });
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.goldContainer,
          border: Border.all(color: colors.gold, width: 2),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            if (letter != null) ...[
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.gold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: KenzColors.onGold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: colors.onGoldContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('+{points} points · {hints}', {
                      'points': state.pointsEarned,
                      'hints': _hintsText(context),
                    }),
                    style: TextStyle(color: colors.onGoldContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
