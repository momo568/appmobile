import 'package:kenz/features/settings/domain/setting_switch.dart';
import 'package:kenz/features/settings/domain/settings_repository.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';

/// Fausse version de [SettingsRepository] pour les tests :
/// les réglages sont gardés en mémoire, sans Hive ni fichier.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([
    this.saved = ThemePreference.system,
    Map<SettingSwitch, bool> switches = const {},
  ]) : switches = {...switches};

  /// Dernier thème sauvegardé (lisible par les tests).
  ThemePreference saved;

  /// Interrupteurs sauvegardés (lisibles par les tests).
  final Map<SettingSwitch, bool> switches;

  @override
  ThemePreference loadThemePreference() => saved;

  @override
  Future<void> saveThemePreference(ThemePreference preference) async {
    saved = preference;
  }

  @override
  bool loadSwitch(SettingSwitch setting) =>
      switches[setting] ?? setting.defaultValue;

  @override
  Future<void> saveSwitch(SettingSwitch setting, bool value) async {
    switches[setting] = value;
  }
}
