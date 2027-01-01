import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/services/game_sensors.dart';
import '../../../../core/services/location_service.dart';
import '../../../adventures/domain/repositories/adventure_repository.dart';
import '../../../settings/domain/setting_switch.dart';
import '../../../settings/presentation/settings_cubit.dart';
import '../../domain/progress_repository.dart';
import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';
import '../widgets/challenge_step_view.dart';
import '../widgets/game_app_bar.dart';
import '../widgets/game_dialogs.dart';
import '../widgets/navigating_view.dart';
import '../widgets/step_discovered_view.dart';

/// Page du jeu (route `/play/:id`) : crée le GameCubit avec les capteurs.
///
/// En **mode démo**, le vrai GPS est remplacé par un faux GPS que le
/// bouton « Avancer de 40 m » rapproche du lieu.
class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.adventureId});

  final String adventureId;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  /// Le faux GPS du mode démo, créé seulement s'il sert.
  FakeLocationService? _demoLocation;

  @override
  void dispose() {
    _demoLocation?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // `select` : on reconstruit seulement si le mode démo change
    // (par exemple avec le bouton « Activer le mode démo » de l'erreur).
    final demoMode = context.select(
      (SettingsCubit cubit) => cubit.state.demoMode,
    );
    final demoLocation = demoMode
        ? (_demoLocation ??= FakeLocationService())
        : null;

    final translations = context.translations;

    return BlocProvider(
      // Nouvelle clé = nouveau GameCubit, qui reprend la partie sauvegardée.
      key: ValueKey(demoMode),
      create: (context) {
        final sensors = context.read<GameSensors>();
        return GameCubit(
          adventures: context.read<AdventureRepository>(),
          progress: context.read<ProgressRepository>(),
          location: demoLocation ?? sensors.location,
          compass: sensors.compass,
          vibration: sensors.vibration,
          shake: sensors.shake,
          notifications: sensors.notification,
          vibrationsEnabled: context
              .read<SettingsCubit>()
              .state
              .vibrationsEnabled,
          translate: translations.tr,
        )..start(widget.adventureId);
      },
      child: GameScreen(
        adventureId: widget.adventureId,
        demoLocation: demoLocation,
      ),
    );
  }
}

/// Écran de jeu : un `switch` exhaustif sur l'état du GameCubit.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.adventureId, this.demoLocation});

  final String adventureId;

  /// Faux GPS du mode démo (`null` hors mode démo).
  final FakeLocationService? demoLocation;

  /// ✕ ou bouton retour : on demande confirmation, puis on quitte.
  Future<void> _quit(BuildContext context) async {
    if (!await confirmQuitAdventure(context) || !context.mounted) return;
    _leave(context);
  }

  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adventures);
    }
  }

  /// Écran du défi (avec ou sans l'attente de 30 s).
  Widget _challengeScaffold(BuildContext context, GameInProgress state) {
    return Scaffold(
      appBar: GameAppBar(
        title: context.tr("Défi de l'étape {n}", {'n': state.step.order}),
        // Pas le nom du lieu : il donnerait la réponse (« Arc d'Antonin le
        // Pieux »). On le découvre seulement après avoir réussi le défi.
        subtitle: context.tr('Lieu mystère'),
        score: state.progress.score,
        onClose: () => _quit(context),
      ),
      body: ChallengeStepView(state: state),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameCubit, GameState>(
      listener: (context, state) {
        // Mode démo : le faux GPS part à 250 m du premier lieu à chercher.
        final demo = demoLocation;
        if (demo != null && demo.position == null && state is GameNavigating) {
          demo.moveTowards(state.step.location, 0);
        }
        if (state is GameFinished) {
          context.go(AppRoutes.treasure(adventureId), extra: state.result);
        }
      },
      builder: (context, state) {
        // Règle 9 : pendant une partie, le bouton retour demande
        // confirmation (PopScope bloque le retour, puis on affiche
        // le dialogue).
        return PopScope(
          canPop: state is! GameInProgress,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _quit(context);
          },
          child: switch (state) {
            GameLoading() ||
            GameFinished() => _LoadingScaffold(onClose: () => _leave(context)),
            GameError(:final message) => _ErrorScaffold(
              message: message,
              onClose: () => _leave(context),
              onRetry: () => context.read<GameCubit>().start(adventureId),
            ),
            GameNavigating() => Scaffold(
              appBar: GameAppBar(
                title: state.adventure.title,
                subtitle: context.tr('Étape {n} sur {total}', {
                  'n': state.step.order,
                  'total': state.adventure.stepCount,
                }),
                score: state.progress.score,
                onClose: () => _quit(context),
              ),
              body: NavigatingView(state: state),
              bottomNavigationBar: NavigatingBottomBar(
                state: state,
                onDemoWalk: demoLocation == null
                    ? null
                    : () => demoLocation?.moveTowards(state.step.location, 40),
              ),
            ),
            GameChallenge() => _challengeScaffold(context, state),
            GameCooldown() => _challengeScaffold(context, state),
            GameStepDiscovered() => Scaffold(
              appBar: GameAppBar(
                title: context.tr('Lieu découvert !'),
                subtitle: context.tr('Étape {n} sur {total}', {
                  'n': state.step.order,
                  'total': state.adventure.stepCount,
                }),
                score: state.progress.score,
                onClose: () => _quit(context),
              ),
              body: StepDiscoveredView(state: state),
            ),
          },
        );
      },
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.tr('Fermer'),
          icon: const Icon(Icons.close),
          onPressed: onClose,
        ),
      ),
      body: Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.tr('Chargement du jeu'),
        ),
      ),
    );
  }
}

/// Erreur : message clair, « Réessayer » et « Activer le mode démo ».
class _ErrorScaffold extends StatelessWidget {
  const _ErrorScaffold({
    required this.message,
    required this.onClose,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onClose;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final demoMode = context.select(
      (SettingsCubit cubit) => cubit.state.demoMode,
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.tr('Fermer'),
          icon: const Icon(Icons.close),
          onPressed: onClose,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_off,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                context.tr(message),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text(context.tr('Réessayer')),
                onPressed: onRetry,
              ),
              if (!demoMode) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.directions_walk),
                  label: Text(context.tr('Activer le mode démo')),
                  onPressed: () => context.read<SettingsCubit>().toggle(
                    SettingSwitch.demoMode,
                    true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
