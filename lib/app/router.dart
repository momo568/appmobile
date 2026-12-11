import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/adventures/domain/repositories/adventure_repository.dart';
import '../features/adventures/presentation/cubit/adventure_detail_cubit.dart';
import '../features/adventures/presentation/cubit/adventures_cubit.dart';
import '../features/adventures/presentation/screens/adventure_detail_screen.dart';
import '../features/adventures/presentation/screens/adventures_screen.dart';
import '../features/game/domain/game_result.dart';
import '../features/game/presentation/screens/game_screen.dart';
import '../features/game/presentation/screens/treasure_placeholder_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'placeholder_screen.dart';
import 'shell_scaffold.dart';

/// Chemins des routes, pour ne pas répéter les textes partout.
abstract final class AppRoutes {
  static const String adventures = '/adventures';
  static const String map = '/map';
  static const String profile = '/profile';
  static const String settings = '/settings';

  /// Détail d'une aventure : `/adventure/sbeitla`.
  static String adventure(String id) => '/adventure/$id';

  /// Jeu d'une aventure : `/play/sbeitla`.
  static String play(String id) => '/play/$id';

  /// Trésor de fin d'aventure : `/play/sbeitla/treasure`.
  /// Le `GameResult` est passé dans `extra` : `context.go(path, extra: result)`.
  static String treasure(String id) => '/play/$id/treasure';
}

/// Crée le routeur de l'application.
///
/// Une fonction (et pas une variable globale) : chaque test peut
/// créer son propre routeur, qui démarre toujours sur `/adventures`.
GoRouter createRouter() {
  return GoRouter(
    initialLocation: AppRoutes.adventures,
    routes: [
      // Les 3 onglets. `indexedStack` garde chaque onglet en mémoire :
      // en revenant sur un onglet, on le retrouve tel qu'on l'a laissé.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adventures,
                // Le Cubit vit tant que l'onglet existe : la liste et les
                // filtres sont gardés quand on change d'onglet.
                builder: (context, state) => BlocProvider(
                  create: (context) =>
                      AdventuresCubit(context.read<AdventureRepository>())
                        ..load(),
                  child: const AdventuresScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.map,
                builder: (context, state) => const PlaceholderScreen(
                  title: 'Carte',
                  message: 'La carte des souvenirs arrive bientôt.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const PlaceholderScreen(
                  title: 'Profil',
                  message: 'Ton profil arrive bientôt.',
                ),
              ),
            ],
          ),
        ],
      ),
      // Hors des onglets : l'écran prend toute la place, sans barre en bas.
      // Route avec paramètre : `:id` est lu dans `state.pathParameters`.
      GoRoute(
        path: '/adventure/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return BlocProvider(
            create: (context) =>
                AdventureDetailCubit(context.read<AdventureRepository>())
                  ..load(id),
            child: AdventureDetailScreen(adventureId: id),
          );
        },
      ),
      // Écran de jeu : GPS, boussole, défis.
      GoRoute(
        path: '/play/:id',
        builder: (context, state) =>
            GamePage(adventureId: state.pathParameters['id'] ?? ''),
      ),
      // Trésor (partie d'Oumaima) : écran provisoire pour l'instant.
      // Route à part (pas sous `/play/:id`) : en allant au trésor avec
      // `context.go`, l'écran de jeu est fermé et le GPS s'arrête.
      GoRoute(
        path: '/play/:id/treasure',
        builder: (context, state) {
          final extra = state.extra;
          return TreasurePlaceholderScreen(
            result: extra is GameResult ? extra : null,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
