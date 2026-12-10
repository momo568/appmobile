import 'package:go_router/go_router.dart';

import '../features/settings/presentation/settings_screen.dart';
import 'placeholder_screen.dart';
import 'shell_scaffold.dart';

/// Chemins des routes, pour ne pas répéter les textes partout.
abstract final class AppRoutes {
  static const String adventures = '/adventures';
  static const String map = '/map';
  static const String profile = '/profile';
  static const String settings = '/settings';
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
                builder: (context, state) => const PlaceholderScreen(
                  title: 'Aventures',
                  message: 'La liste des aventures arrive bientôt.',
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
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
