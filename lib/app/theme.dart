import 'package:flutter/material.dart';

import '../core/theme/kenz_colors.dart';

/// Thèmes clair et sombre de Kenz (Material 3, activé par défaut).
///
/// Toutes les couleurs sont calculées à partir d'une seule couleur de base
/// (vert sarcelle) avec `ColorScheme.fromSeed`.
abstract final class AppTheme {
  static const Color seedColor = Color(0xFF0F6E56);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      // `tall` : les styles que Flutter utilise pour l'arabe. Aucun espace
      // entre les lettres, car elles sont attachées dans un mot.
      typography: Typography.material2021(
        colorScheme: colorScheme,
        tall: Typography.tall2021.apply(letterSpacingFactor: 0),
      ),
      // Cartes des maquettes : sans ombre, très arrondies, sur le fond teinté.
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      // Grand bouton principal en forme de pilule (« Commencer l'aventure »).
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      extensions: [
        brightness == Brightness.light ? KenzColors.light : KenzColors.dark,
      ],
    );
  }
}
