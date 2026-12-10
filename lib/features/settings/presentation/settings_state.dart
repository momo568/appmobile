import 'package:equatable/equatable.dart';

import '../domain/theme_preference.dart';

/// État des réglages affiché par l'application.
///
/// [Equatable] compare deux états par leurs valeurs : si on émet un état
/// identique à l'état courant, aucun widget n'est reconstruit.
/// Les sons, les vibrations et le mode démo s'ajouteront ici plus tard.
final class SettingsState extends Equatable {
  const SettingsState({required this.themePreference});

  final ThemePreference themePreference;

  /// Copie de l'état en changeant seulement les champs donnés.
  SettingsState copyWith({ThemePreference? themePreference}) {
    return SettingsState(
      themePreference: themePreference ?? this.themePreference,
    );
  }

  @override
  List<Object?> get props => [themePreference];
}
