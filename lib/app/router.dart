import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/adventures/domain/repositories/adventure_repository.dart';
import '../features/adventures/presentation/cubit/adventure_detail_cubit.dart';
import '../features/adventures/presentation/cubit/adventures_cubit.dart';
import '../features/adventures/presentation/screens/adventure_detail_screen.dart';
import '../features/adventures/presentation/screens/adventures_screen.dart';
import '../features/game/domain/certificate.dart';
import '../features/game/domain/game_result.dart';
import '../features/game/presentation/screens/certificate_screen.dart';
import '../features/game/presentation/screens/game_screen.dart';
import '../features/game/presentation/screens/treasure_screen.dart';
import '../features/game/presentation/widgets/treasure_sound.dart';
import '../features/memories/domain/memory.dart';
import '../features/memories/presentation/screens/memories_screen.dart';
import '../features/memories/presentation/screens/memory_detail_screen.dart';
import '../features/memories/presentation/screens/new_memory_screen.dart';
import '../features/nearby/presentation/nearby_sites_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/widgets/record_result.dart';
import '../features/settings/presentation/settings_cubit.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/settings_state.dart';
import 'shell_scaffold.dart';

/// Chemins des routes, pour ne pas répéter les textes partout.
abstract final class AppRoutes {
  static const String adventures = '/adventures';
  static const String map = '/map';
  static const String profile = '/profile';
  static const String settings = '/settings';

  /// Sites historiques à proximité (bonus, Wikipédia).
  static const String nearby = '/nearby';

  /// Nouveau souvenir. Un `MemoryDraft` pré-rempli peut être passé
  /// dans `extra` (ex. depuis le défi photo).
  static const String newMemory = '/memory/new';

  /// Un souvenir : `/memory/1733990400000000`.
  static String memory(String id) => '/memory/$id';

  /// Détail d'une aventure : `/adventure/sbeitla`.
  static String adventure(String id) => '/adventure/$id';

  /// Jeu d'une aventure : `/play/sbeitla`.
  static String play(String id) => '/play/$id';

  /// Trésor de fin d'aventure : `/play/sbeitla/treasure`.
  /// Le `GameResult` est passé dans `extra` : `context.go(path, extra: result)`.
  static String treasure(String id) => '/play/$id/treasure';

  /// Le diplôme en PDF. Le `Certificate` est passé dans `extra`.
  static const String certificate = '/certificate';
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
                  // Nouvelle langue : on relit les aventures traduites.
                  child: BlocListener<SettingsCubit, SettingsState>(
                    listenWhen: (previous, current) =>
                        previous.language != current.language,
                    listener: (context, _) =>
                        context.read<AdventuresCubit>().load(),
                    child: const AdventuresScreen(),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.map,
                builder: (context, state) => const MemoriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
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
      // Trésor : coffre animé, score, temps et certificat.
      // Route à part (pas sous `/play/:id`) : en allant au trésor avec
      // `context.go`, l'écran de jeu est fermé et le GPS s'arrête.
      GoRoute(
        path: '/play/:id/treasure',
        builder: (context, state) {
          final extra = state.extra;
          final result = extra is GameResult ? extra : null;
          // La partie est enregistrée dans le profil à l'ouverture du trésor.
          return RecordResult(
            result: result,
            child: TreasureSound(
              enabled: result != null,
              child: TreasureScreen(result: result),
            ),
          );
        },
      ),
      // Certificat : ouvert depuis le trésor ou l'historique du profil.
      // Sans certificat (lien direct), on va au profil.
      GoRoute(
        path: AppRoutes.certificate,
        redirect: (context, state) =>
            state.extra is Certificate ? null : AppRoutes.profile,
        builder: (context, state) =>
            CertificateScreen(certificate: state.extra! as Certificate),
      ),
      // Souvenirs. `/memory/new` est placé avant `/memory/:id` :
      // sinon « new » serait lu comme un identifiant.
      GoRoute(
        path: AppRoutes.newMemory,
        builder: (context, state) {
          final extra = state.extra;
          return NewMemoryScreen(
            initial: extra is MemoryDraft ? extra : const MemoryDraft(),
          );
        },
      ),
      GoRoute(
        path: '/memory/:id',
        builder: (context, state) =>
            MemoryDetailScreen(memoryId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.nearby,
        builder: (context, state) => const NearbySitesScreen(),
      ),
    ],
  );
}
