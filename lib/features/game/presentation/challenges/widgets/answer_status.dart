import 'package:flutter/material.dart';

/// État d'une réponse dans un défi : pas encore donnée, juste ou fausse.
enum AnswerStatus {
  pending,
  correct,
  wrong;

  /// Couleurs de fond, de bordure et de texte pour cet état.
  /// Elles viennent du `ColorScheme` : elles marchent en thème clair et sombre.
  AnswerColors colors(ColorScheme scheme) => switch (this) {
    pending => (
      background: scheme.surfaceContainerLow,
      border: scheme.outlineVariant,
      foreground: scheme.onSurface,
    ),
    correct => (
      background: scheme.primaryContainer,
      border: scheme.primary,
      foreground: scheme.onPrimaryContainer,
    ),
    wrong => (
      background: scheme.errorContainer,
      border: scheme.error,
      foreground: scheme.onErrorContainer,
    ),
  };
}

/// Les trois couleurs d'un état de réponse.
typedef AnswerColors = ({Color background, Color border, Color foreground});
