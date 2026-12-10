/// Thème choisi par l'utilisateur dans les réglages.
///
/// Enum amélioré (enhanced enum) : chaque valeur porte son libellé français.
/// La couche domain ne dépend pas de Flutter : la conversion en `ThemeMode`
/// se fait dans la couche presentation.
enum ThemePreference {
  system('Système'),
  light('Clair'),
  dark('Sombre');

  const ThemePreference(this.label);

  /// Texte affiché à l'écran.
  final String label;
}
