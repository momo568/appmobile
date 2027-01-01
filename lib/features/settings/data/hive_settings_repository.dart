import 'package:hive/hive.dart';

import '../../../core/l10n/app_language.dart';
import '../domain/setting_switch.dart';
import '../domain/settings_repository.dart';
import '../domain/theme_preference.dart';

/// Réglages stockés sur le téléphone dans une boîte Hive.
///
/// Convention du projet : pas de génération de code Hive, on range
/// des valeurs simples : le nom de l'enum pour le thème (par exemple
/// `'dark'`), un `bool` pour chaque interrupteur (clé = nom de l'enum).
class HiveSettingsRepository implements SettingsRepository {
  HiveSettingsRepository(this._box);

  /// Nom de la boîte Hive, ouverte dans `main.dart`.
  static const String boxName = 'settings';
  static const String _themeKey = 'themePreference';
  static const String _languageKey = 'language';
  static const String _playerNameKey = 'playerName';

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

  @override
  bool loadSwitch(SettingSwitch setting) {
    final Object? saved = _box.get(setting.name);
    // Rien de sauvegardé, ou une valeur qui n'est pas un booléen.
    return saved is bool ? saved : setting.defaultValue;
  }

  @override
  Future<void> saveSwitch(SettingSwitch setting, bool value) {
    return _box.put(setting.name, value);
  }

  @override
  AppLanguage loadLanguage() {
    final Object? saved = _box.get(_languageKey);
    return AppLanguage.values.firstWhere(
      (language) => language.code == saved,
      orElse: () => AppLanguage.french,
    );
  }

  @override
  Future<void> saveLanguage(AppLanguage language) {
    return _box.put(_languageKey, language.code);
  }

  @override
  String loadPlayerName() {
    final Object? saved = _box.get(_playerNameKey);
    return saved is String ? saved : '';
  }

  @override
  Future<void> savePlayerName(String name) {
    return _box.put(_playerNameKey, name);
  }
}
