/// Réglages « oui / non » de l'application.
///
/// Enum amélioré : chaque interrupteur porte son libellé français, une
/// explication et sa valeur au premier lancement.
enum SettingSwitch {
  sounds(
    label: 'Sons',
    description: 'Sons du jeu, par exemple à l’ouverture du coffre.',
    defaultValue: true,
  ),
  vibrations(
    label: 'Vibrations',
    description: 'Le téléphone vibre de plus en plus vite près du lieu.',
    defaultValue: true,
  ),
  demoMode(
    label: 'Mode démo',
    description:
        'Faux GPS pour jouer sans se déplacer : un bouton '
        '« Avancer de 40 m » rapproche du lieu.',
    defaultValue: false,
  );

  const SettingSwitch({
    required this.label,
    required this.description,
    required this.defaultValue,
  });

  /// Titre affiché à l'écran.
  final String label;

  /// Phrase d'explication, sous le titre.
  final String description;

  /// Valeur au premier lancement.
  final bool defaultValue;
}
