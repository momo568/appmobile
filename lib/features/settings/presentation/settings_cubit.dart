import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/app_language.dart';
import '../domain/setting_switch.dart';
import '../domain/settings_repository.dart';
import '../domain/theme_preference.dart';
import 'settings_state.dart';

/// ViewModel des réglages (MVVM) : garde les choix du joueur et les
/// sauvegarde.
class SettingsCubit extends Cubit<SettingsState> {
  /// L'état de départ est lu dans le stockage : les choix sont gardés
  /// après la fermeture de l'application.
  SettingsCubit(this._repository)
    : super(
        SettingsState(
          themePreference: _repository.loadThemePreference(),
          soundsEnabled: _repository.loadSwitch(SettingSwitch.sounds),
          vibrationsEnabled: _repository.loadSwitch(SettingSwitch.vibrations),
          demoMode: _repository.loadSwitch(SettingSwitch.demoMode),
          language: _repository.loadLanguage(),
          playerName: _repository.loadPlayerName(),
        ),
      );

  final SettingsRepository _repository;

  /// Change le thème de toute l'application.
  Future<void> changeTheme(ThemePreference preference) async {
    // Déjà le thème actif : rien à afficher ni à sauvegarder.
    if (preference == state.themePreference) return;
    // On met d'abord l'écran à jour, puis on sauvegarde sur le téléphone.
    emit(state.copyWith(themePreference: preference));
    await _repository.saveThemePreference(preference);
  }

  /// Allume ou éteint un interrupteur (sons, vibrations, mode démo).
  Future<void> toggle(SettingSwitch setting, bool value) async {
    if (state.isOn(setting) == value) return;
    emit(switch (setting) {
      SettingSwitch.sounds => state.copyWith(soundsEnabled: value),
      SettingSwitch.vibrations => state.copyWith(vibrationsEnabled: value),
      SettingSwitch.demoMode => state.copyWith(demoMode: value),
    });
    await _repository.saveSwitch(setting, value);
  }

  /// Change la langue de l'interface et des énigmes.
  ///
  /// On sauvegarde **avant** d'émettre : la liste des aventures se recharge
  /// dès le nouvel état, et elle doit lire la nouvelle langue.
  Future<void> changeLanguage(AppLanguage language) async {
    if (language == state.language) return;
    await _repository.saveLanguage(language);
    if (isClosed) return;
    emit(state.copyWith(language: language));
  }

  /// Garde le nom écrit sur le certificat.
  Future<void> changePlayerName(String name) async {
    final trimmed = name.trim();
    if (trimmed == state.playerName) return;
    emit(state.copyWith(playerName: trimmed));
    await _repository.savePlayerName(trimmed);
  }
}
