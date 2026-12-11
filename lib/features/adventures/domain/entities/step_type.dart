/// Les 14 façons de valider une étape (champ `type` du JSON).
///
/// Enum « amélioré » (Dart 3) : chaque valeur porte son libellé en français.
/// L'icône, qui dépend de Flutter, est ajoutée dans la couche presentation
/// (`step_type_ui.dart`) : le domain reste du Dart pur, sans Flutter.
enum StepType {
  gps('Arrivée GPS'),
  qr('QR code'),
  compass('Boussole'),
  photo('Photo'),
  puzzle('Puzzle'),
  anagram('Anagramme'),
  quiz('Quiz'),
  voice('Voix'),
  imageTap("Toucher l'image"),
  order("Remettre dans l'ordre"),
  text('Réponse écrite'),
  sound('Son'),
  trueFalse('Vrai ou faux'),
  code('Code secret');

  const StepType(this.label);

  /// Libellé affiché à l'utilisateur.
  final String label;
}
