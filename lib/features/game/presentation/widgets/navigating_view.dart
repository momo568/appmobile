import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../domain/step_state.dart';
import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';
import 'compass_view.dart';
import 'game_dialogs.dart';
import 'heat_gauge.dart';
import 'hints_card.dart';
import 'riddle_card.dart';
import 'step_progress_bar.dart';
import 'treasure_code_row.dart';

/// Le joueur cherche le lieu : énigme, boussole, distance, chaleur.
///
/// Les boutons appellent le GameCubit avec `context.read` : le widget
/// affiche l'état, il ne calcule rien (MVVM).
class NavigatingView extends StatelessWidget {
  const NavigatingView({super.key, required this.state});

  final GameNavigating state;

  @override
  Widget build(BuildContext context) {
    final header = [
      StepProgressBar(
        stepCount: state.adventure.stepCount,
        currentIndex: state.progress.currentStepIndex,
      ),
      const SizedBox(height: 16),
      TreasureCodeRow(
        letters: state.progress.letters,
        letterCount: state.adventure.letterCount,
      ),
      const SizedBox(height: 16),
      RiddleCard(riddle: state.step.riddle),
      if (state.revealedHints.isNotEmpty) ...[
        const SizedBox(height: 12),
        HintsCard(hints: state.revealedHints),
      ],
      if (state.hintsLeft > 0) ...[
        const SizedBox(height: 8),
        const _ShakeTip(),
      ],
      if (!state.notificationsAllowed) ...[
        const SizedBox(height: 8),
        const _NotificationsOffTip(),
      ],
    ];
    final guide = [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: _Compass(state: state),
        ),
      ),
      const SizedBox(height: 16),
      _Distance(state: state),
      const SizedBox(height: 16),
      HeatGauge(distance: state.distance),
      if (state.step.fallbackQuestion != null) ...[
        const SizedBox(height: 8),
        Center(child: _FallbackButton(state: state)),
      ],
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Tablette ou paysage : deux colonnes côte à côte.
        if (constraints.maxWidth >= 600) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: header,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: guide,
                ),
              ),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [...header, const SizedBox(height: 24), ...guide],
        );
      },
    );
  }
}

class _Compass extends StatelessWidget {
  const _Compass({required this.state});

  final GameNavigating state;

  @override
  Widget build(BuildContext context) {
    final distance = state.distance;
    final bearing = state.bearing;
    return Semantics(
      label: distance == null || bearing == null
          ? context.tr('Boussole : en attente de ta position')
          : context.tr(
              'Boussole : le lieu est à {n} mètres, cap au {direction}',
              {
                'n': distance.round(),
                'direction': context.tr(CompassPoint.fromBearing(bearing).label),
              },
            ),
      excludeSemantics: true,
      child: CompassView(heading: state.heading, bearing: bearing),
    );
  }
}

class _Distance extends StatelessWidget {
  const _Distance({required this.state});

  final GameNavigating state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final distance = state.distance;
    final bearing = state.bearing;
    if (distance == null || bearing == null) {
      return Text(
        context.tr('Recherche de ta position GPS…'),
        textAlign: TextAlign.center,
        style: textTheme.titleMedium,
      );
    }
    return Column(
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${distance.round()}',
                style: textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: ' ${context.tr('m')}',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          context.tr('Cap au {direction}', {
            'direction': context.tr(CompassPoint.fromBearing(bearing).label),
          }),
          textAlign: TextAlign.center,
          style: textTheme.titleMedium,
        ),
        if (state.heading == null)
          Text(
            context.tr('Boussole indisponible : le nord est en haut.'),
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
      ],
    );
  }
}

/// « Lieu fermé ? » : la question de secours remplace l'arrivée GPS.
class _FallbackButton extends StatelessWidget {
  const _FallbackButton({required this.state});

  final GameNavigating state;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      icon: const Icon(Icons.block),
      label: Text(context.tr('Lieu fermé ou inaccessible ?')),
      onPressed: () async {
        final question = state.step.fallbackQuestion;
        if (question == null) return;
        final cubit = context.read<GameCubit>();
        final messenger = ScaffoldMessenger.of(context);
        final translations = context.translations;
        final answer = await askFallbackQuestion(context, question.question);
        if (answer == null) return;
        final accepted = await cubit.answerFallback(answer);
        if (!accepted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(translations.tr("Ce n'est pas la bonne réponse.")),
            ),
          );
        }
      },
    );
  }
}

/// Astuce sous l'énigme : secouer le téléphone donne un indice (règle 4).
class _ShakeTip extends StatelessWidget {
  const _ShakeTip();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.vibration, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.tr(
              'Bloqué ? Secoue le téléphone (ou touche « Indice ») '
              'pour un indice.',
            ),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// Notifications refusées (règle 14) : on explique ce que cela change.
class _NotificationsOffTip extends StatelessWidget {
  const _NotificationsOffTip();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          Icons.notifications_off_outlined,
          size: 20,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.tr(
              'Notifications refusées : Kenz ne pourra pas te prévenir à '
              '50 m du lieu. Tu peux les autoriser dans les réglages du '
              'téléphone.',
            ),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// Barre du bas : « Indice » et « Relever le défi ».
///
/// En mode démo, un bouton « Avancer de 40 m » s'ajoute au-dessus. Il est
/// dans la barre, et pas flottant : il ne cache ni la distance ni le cap.
class NavigatingBottomBar extends StatelessWidget {
  const NavigatingBottomBar({super.key, required this.state, this.onDemoWalk});

  final GameNavigating state;

  /// Avance le faux GPS (`null` hors mode démo : pas de bouton).
  final VoidCallback? onDemoWalk;

  @override
  Widget build(BuildContext context) {
    final unlocked = state.stepState is StepUnlocked;
    final hintsLeft = state.hintsLeft;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onDemoWalk != null) ...[
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.directions_walk),
                  label: Text(context.tr('Avancer de 40 m')),
                  onPressed: onDemoWalk,
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.lightbulb_outline),
                      label: Text(
                        context.tr('Indice · {n}', {'n': hintsLeft}),
                        maxLines: 1,
                      ),
                      onPressed: hintsLeft == 0
                          ? null
                          : () => context.read<GameCubit>().useHint(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: FilledButton.icon(
                      icon: Icon(unlocked ? Icons.flag : Icons.lock),
                      label: Text(
                        unlocked
                            ? context.tr('Relever le défi')
                            : context.tr('Défi à 30 m'),
                      ),
                      onPressed: unlocked
                          ? () => context.read<GameCubit>().openChallenge()
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
