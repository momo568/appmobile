import 'setting_switch.dart';
import 'theme_preference.dart';

/// Contrat de stockage des réglages.
///
/// Le Cubit ne connaît que ce contrat, pas Hive : dans les tests,
/// on le remplace par une fausse version gardée en mémoire.
abstract interface class SettingsRepository {
  /// Thème sauvegardé, ou [ThemePreference.system] au premier lancement.
  ThemePreference loadThemePreference();

  /// Sauvegarde le thème choisi sur le téléphone.
  Future<void> saveThemePreference(ThemePreference preference);

  /// Valeur sauvegardée d'un interrupteur, ou sa valeur par défaut.
  bool loadSwitch(SettingSwitch setting);

  /// Sauvegarde la valeur d'un interrupteur.
  Future<void> saveSwitch(SettingSwitch setting, bool value);
}
