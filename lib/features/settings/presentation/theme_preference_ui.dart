import 'package:flutter/material.dart';

import '../domain/theme_preference.dart';

/// Ce dont l'interface a besoin pour un [ThemePreference] : le `ThemeMode`
/// de Flutter et une icône. Les `switch` sont exhaustifs : si on ajoute
/// une valeur à l'enum, le compilateur signale les cas oubliés.
extension ThemePreferenceUi on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  IconData get icon => switch (this) {
    ThemePreference.system => Icons.brightness_auto,
    ThemePreference.light => Icons.light_mode,
    ThemePreference.dark => Icons.dark_mode,
  };
}
