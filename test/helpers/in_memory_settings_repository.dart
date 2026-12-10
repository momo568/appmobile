import 'package:kenz/features/settings/domain/settings_repository.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';

/// Fausse version de [SettingsRepository] pour les tests :
/// le thème est gardé en mémoire, sans Hive ni fichier.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this.saved = ThemePreference.system]);

  /// Dernier thème sauvegardé (lisible par les tests).
  ThemePreference saved;

  @override
  ThemePreference loadThemePreference() => saved;

  @override
  Future<void> saveThemePreference(ThemePreference preference) async {
    saved = preference;
  }
}
