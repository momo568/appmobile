import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/app_language.dart';
import '../core/l10n/translations.dart';
import '../core/services/game_sensors.dart';
import '../features/adventures/domain/repositories/adventure_repository.dart';
import '../features/game/domain/progress_repository.dart';
import '../features/memories/domain/memory_repository.dart';
import '../features/nearby/domain/nearby_sites_repository.dart';
import '../features/memories/domain/solved_steps_reader.dart';
import '../features/memories/presentation/memories_cubit.dart';
import '../features/memories/presentation/solved_steps_cubit.dart';
import '../features/profile/domain/result_repository.dart';
import '../features/profile/presentation/profile_cubit.dart';
import '../features/places/domain/place_repository.dart';
import '../features/settings/domain/settings_repository.dart';
import '../features/settings/presentation/settings_cubit.dart';
import '../features/settings/presentation/settings_state.dart';
import '../features/settings/presentation/theme_preference_ui.dart';
import '../features/weather/domain/weather_repository.dart';
import 'router.dart';
import 'theme.dart';

/// Racine de l'application Kenz.
///
/// StatefulWidget : le routeur doit être créé une seule fois,
/// et pas à chaque reconstruction (par exemple quand le thème change).
class KenzApp extends StatefulWidget {
  const KenzApp({
    super.key,
    required this.settingsRepository,
    required this.adventureRepository,
    required this.placeRepository,
    required this.weatherRepository,
    required this.progressRepository,
    required this.sensors,
    required this.memoryRepository,
    required this.resultRepository,
    required this.nearbySitesRepository,
  });

  /// Les repositories sont reçus de `main.dart` (vraies versions)
  /// ou d'un test (fausses versions en mémoire).
  final SettingsRepository settingsRepository;
  final AdventureRepository adventureRepository;
  final PlaceRepository placeRepository;
  final WeatherRepository weatherRepository;
  final ProgressRepository progressRepository;

  /// GPS, boussole et vibrations (vrais capteurs ou fausses versions).
  final GameSensors sensors;

  /// Souvenirs (Hive sur le téléphone, en mémoire dans les tests).
  final MemoryRepository memoryRepository;

  /// Historique des parties terminées (pour le profil).
  final ResultRepository resultRepository;

  /// Sites proches lus sur Wikipédia (bonus).
  final NearbySitesRepository nearbySitesRepository;

  @override
  State<KenzApp> createState() => _KenzAppState();
}

class _KenzAppState extends State<KenzApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Les repositories et le SettingsCubit sont placés au-dessus de
    // MaterialApp : tous les écrans et widgets peuvent les lire avec
    // context.read (par exemple WikipediaSummaryCard).
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AdventureRepository>.value(
          value: widget.adventureRepository,
        ),
        RepositoryProvider<PlaceRepository>.value(
          value: widget.placeRepository,
        ),
        RepositoryProvider<WeatherRepository>.value(
          value: widget.weatherRepository,
        ),
        RepositoryProvider<ProgressRepository>.value(
          value: widget.progressRepository,
        ),
        RepositoryProvider<GameSensors>.value(value: widget.sensors),
        RepositoryProvider<NearbySitesRepository>.value(
          value: widget.nearbySitesRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(widget.settingsRepository)),
          // Souvenirs : lus une fois au démarrage, partagés par la liste,
          // l'ajout et le détail.
          BlocProvider(
            create: (_) => MemoriesCubit(widget.memoryRepository)..load(),
          ),
          // Étapes réussies sur la carte : relues à chaque retour
          // sur l'onglet Carte.
          BlocProvider(
            create: (_) => SolvedStepsCubit(
              SolvedStepsReader(
                adventures: widget.adventureRepository,
                progress: widget.progressRepository,
                results: widget.resultRepository,
              ),
            ),
          ),
          // Profil : lu au démarrage, mis à jour à chaque trésor trouvé.
          BlocProvider(
            create: (_) => ProfileCubit(widget.resultRepository)..load(),
          ),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          // On reconstruit MaterialApp seulement si le thème ou la langue
          // change.
          buildWhen: (previous, current) =>
              previous.themePreference != current.themePreference ||
              previous.language != current.language,
          builder: (context, settings) {
            return MaterialApp.router(
              title: 'Kenz',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themePreference.themeMode,
              // Langue choisie dans les réglages (et pas celle du
              // téléphone), y compris pour les textes de Material.
              locale: settings.language.locale,
              supportedLocales: [
                for (final language in AppLanguage.values) language.locale,
              ],
              localizationsDelegates: [
                TranslationsDelegate(settings.language),
                ...GlobalMaterialLocalizations.delegates,
              ],
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
