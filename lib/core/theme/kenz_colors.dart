import 'package:flutter/material.dart';

/// Couleurs de Kenz en plus de celles de Material 3 : le doré des lettres,
/// des badges et du trésor (voir les maquettes).
///
/// `ThemeExtension` : ces couleurs changent avec le thème clair ou sombre,
/// comme celles du `ColorScheme`.
@immutable
class KenzColors extends ThemeExtension<KenzColors> {
  const KenzColors({
    required this.gold,
    required this.goldContainer,
    required this.onGoldContainer,
  });

  /// Doré vif (étoile du trésor, lettres gagnées).
  final Color gold;

  /// Fond doré clair des badges.
  final Color goldContainer;

  /// Texte et icônes posés sur [goldContainer] (contraste suffisant).
  final Color onGoldContainer;

  /// Texte et icônes posés sur [gold] : marron foncé dans les deux thèmes,
  /// car [gold] est clair en thème clair comme en thème sombre.
  static const Color onGold = Color(0xFF3B2800);

  static const KenzColors light = KenzColors(
    gold: Color(0xFFE0A72E),
    goldContainer: Color(0xFFFBEBC7),
    onGoldContainer: Color(0xFF5C3D00),
  );

  static const KenzColors dark = KenzColors(
    gold: Color(0xFFF2C25B),
    goldContainer: Color(0xFF5C4300),
    onGoldContainer: Color(0xFFFFE3A6),
  );

  @override
  KenzColors copyWith({
    Color? gold,
    Color? goldContainer,
    Color? onGoldContainer,
  }) {
    return KenzColors(
      gold: gold ?? this.gold,
      goldContainer: goldContainer ?? this.goldContainer,
      onGoldContainer: onGoldContainer ?? this.onGoldContainer,
    );
  }

  /// Mélange deux jeux de couleurs (animation lors du changement de thème).
  @override
  KenzColors lerp(ThemeExtension<KenzColors>? other, double t) {
    if (other is! KenzColors) return this;
    return KenzColors(
      gold: Color.lerp(gold, other.gold, t) ?? gold,
      goldContainer:
          Color.lerp(goldContainer, other.goldContainer, t) ?? goldContainer,
      onGoldContainer:
          Color.lerp(onGoldContainer, other.onGoldContainer, t) ??
          onGoldContainer,
    );
  }
}

/// Raccourci : `context.kenzColors.gold`, sans opérateur `!`.
extension KenzColorsContext on BuildContext {
  KenzColors get kenzColors =>
      Theme.of(this).extension<KenzColors>() ?? KenzColors.light;
}
