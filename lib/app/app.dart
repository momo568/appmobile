import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../features/settings/domain/settings_repository.dart';
import '../features/settings/presentation/settings_cubit.dart';
import '../features/settings/presentation/settings_state.dart';
import '../features/settings/presentation/theme_preference_ui.dart';
import 'router.dart';
import 'theme.dart';

/// Racine de l'application Kenz.
///
/// StatefulWidget : le routeur doit être créé une seule fois,
/// et pas à chaque reconstruction (par exemple quand le thème change).
class KenzApp extends StatefulWidget {
  const KenzApp({super.key, required this.settingsRepository});

  /// Reçu de `main.dart` (Hive) ou d'un test (fausse version en mémoire).
  final SettingsRepository settingsRepository;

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
    // Le SettingsCubit est placé au-dessus de MaterialApp :
    // tous les écrans peuvent le lire.
    return BlocProvider(
      create: (_) => SettingsCubit(widget.settingsRepository),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        // On reconstruit MaterialApp seulement si le thème change.
        buildWhen: (previous, current) =>
            previous.themePreference != current.themePreference,
        builder: (context, settings) {
          return MaterialApp.router(
            title: 'Kenz',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themePreference.themeMode,
            // Interface en français, y compris les textes de Material.
            locale: const Locale('fr'),
            supportedLocales: const [Locale('fr')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
