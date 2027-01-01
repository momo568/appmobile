import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/services/game_sensors.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../../adventures/presentation/step_type_ui.dart';
import '../../../memories/domain/memory.dart';
import '../challenges/challenge_view.dart';
import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';
import 'cooldown_banner.dart';
import 'hints_card.dart';
import 'riddle_card.dart';
import 'treasure_code_row.dart';

/// Le joueur est sur le lieu : énigme, puis le widget du défi.
///
/// Pendant l'attente de 30 s, le défi reste affiché (avec la réponse en
/// rouge) mais ne réagit plus. Après l'attente, `ValueKey(attempt)`
/// change : Flutter recrée le défi, qui repart de zéro.
class ChallengeStepView extends StatelessWidget {
  const ChallengeStepView({super.key, required this.state});

  /// [GameChallenge] ou [GameCooldown].
  final GameInProgress state;

  @override
  Widget build(BuildContext context) {
    final (attempt, secondsLeft) = switch (state) {
      GameChallenge(:final attempt) => (attempt, null),
      GameCooldown(:final attempt, :final secondsLeft) => (
        attempt,
        secondsLeft,
      ),
      _ => (1, null),
    };
    final type = state.step.type;
    final cubit = context.read<GameCubit>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        // Tout le haut est dans une seule Column : le défi garde ainsi la
        // même place dans la liste, et ne perd pas son état (pièces du
        // puzzle, texte tapé) quand un indice ou l'attente apparaît.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Chip(
                avatar: Icon(type.icon),
                label: Text(context.tr(type.label)),
              ),
            ),
            const SizedBox(height: 12),
            RiddleCard(riddle: state.step.riddle),
            const SizedBox(height: 16),
            // Code secret : le joueur a besoin de voir ses lettres.
            if (state.step.challenge is CodeChallenge) ...[
              TreasureCodeRow(
                letters: state.progress.letters,
                letterCount: state.adventure.letterCount,
              ),
              const SizedBox(height: 16),
            ],
            if (state.revealedHints.isNotEmpty) ...[
              HintsCard(hints: state.revealedHints),
              const SizedBox(height: 16),
            ],
            // Pas de nouvel indice pendant les 30 s d'attente.
            if (state.hintsLeft > 0 && secondsLeft == null) ...[
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(context.tr('Indice · {n}', {'n': state.hintsLeft})),
                onPressed: cubit.useHint,
              ),
              const SizedBox(height: 16),
            ],
            if (secondsLeft != null) ...[
              CooldownBanner(secondsLeft: secondsLeft),
              const SizedBox(height: 16),
            ],
          ],
        ),
        IgnorePointer(
          ignoring: secondsLeft != null,
          child: ChallengeView(
            key: ValueKey(attempt),
            challenge: state.step.challenge,
            onSolved: cubit.challengeSolved,
            onFailed: cubit.challengeFailed,
            // Défi photo : la photo devient un souvenir de cette étape.
            photoMemory: MemoryDraft.atStep(
              adventureId: state.adventure.id,
              stepName: state.step.name,
              position: state.step.location,
            ),
            sensors: context.read<GameSensors>(),
          ),
        ),
      ],
    );
  }
}
