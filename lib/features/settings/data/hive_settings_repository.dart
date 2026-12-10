import 'package:hive/hive.dart';

import '../domain/settings_repository.dart';
import '../domain/theme_preference.dart';

/// Réglages stockés sur le téléphone dans une boîte Hive.
///
/// Convention du projet : pas de génération de code Hive, on range
/// des valeurs simples (ici le nom de l'enum, par exemple `'dark'`).
class HiveSettingsRepository implements SettingsRepository {
  HiveSettingsRepository(this._box);

  /// Nom de la boîte Hive, ouverte dans `main.dart`.
  static const String boxName = 'settings';
  static const String _themeKey = 'themePreference';

  final Box<dynamic> _box;

  @override
  ThemePreference loadThemePreference() {
    final Object? saved = _box.get(_themeKey);
    // Rien de sauvegardé (premier lancement) ou valeur inconnue → thème du système.
    return ThemePreference.values.firstWhere(
      (preference) => preference.name == saved,
      orElse: () => ThemePreference.system,
    );
  }

  @override
  Future<void> saveThemePreference(ThemePreference preference) {
    return _box.put(_themeKey, preference.name);
  }
}
