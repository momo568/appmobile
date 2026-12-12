import 'package:equatable/equatable.dart';

import '../domain/setting_switch.dart';
import '../domain/theme_preference.dart';

/// État des réglages affiché par l'application.
///
/// [Equatable] compare deux états par leurs valeurs : si on émet un état
/// identique à l'état courant, aucun widget n'est reconstruit.
final class SettingsState extends Equatable {
  const SettingsState({
    required this.themePreference,
    this.soundsEnabled = true,
    this.vibrationsEnabled = true,
    this.demoMode = false,
  });

  final ThemePreference themePreference;
  final bool soundsEnabled;
  final bool vibrationsEnabled;

  /// Mode démo : faux GPS et bouton « Avancer de 40 m » dans le jeu.
  final bool demoMode;

  /// Valeur d'un interrupteur (`switch` exhaustif sur l'enum).
  bool isOn(SettingSwitch setting) => switch (setting) {
    SettingSwitch.sounds => soundsEnabled,
    SettingSwitch.vibrations => vibrationsEnabled,
    SettingSwitch.demoMode => demoMode,
  };

  /// Copie de l'état en changeant seulement les champs donnés.
  SettingsState copyWith({
    ThemePreference? themePreference,
    bool? soundsEnabled,
    bool? vibrationsEnabled,
    bool? demoMode,
  }) {
    return SettingsState(
      themePreference: themePreference ?? this.themePreference,
      soundsEnabled: soundsEnabled ?? this.soundsEnabled,
      vibrationsEnabled: vibrationsEnabled ?? this.vibrationsEnabled,
      demoMode: demoMode ?? this.demoMode,
    );
  }

  @override
  List<Object?> get props => [
    themePreference,
    soundsEnabled,
    vibrationsEnabled,
    demoMode,
  ];
}
