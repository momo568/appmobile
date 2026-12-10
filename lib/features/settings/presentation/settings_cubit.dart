import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/settings_repository.dart';
import '../domain/theme_preference.dart';
import 'settings_state.dart';

/// ViewModel des réglages (MVVM) : garde le thème choisi et le sauvegarde.
class SettingsCubit extends Cubit<SettingsState> {
  /// L'état de départ est lu dans le stockage : le choix est gardé
  /// après la fermeture de l'application.
  SettingsCubit(this._repository)
    : super(SettingsState(themePreference: _repository.loadThemePreference()));

  final SettingsRepository _repository;

  /// Change le thème de toute l'application.
  Future<void> changeTheme(ThemePreference preference) async {
    // Déjà le thème actif : rien à afficher ni à sauvegarder.
    if (preference == state.themePreference) return;
    // On met d'abord l'écran à jour, puis on sauvegarde sur le téléphone.
    emit(state.copyWith(themePreference: preference));
    await _repository.saveThemePreference(preference);
  }
}
