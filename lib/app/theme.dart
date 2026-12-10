import 'package:flutter/material.dart';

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
    return ThemeData(colorScheme: colorScheme);
  }
}
