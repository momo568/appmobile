import '../../game/domain/game_result.dart';

/// Badges du profil.
///
/// Enum amélioré : chaque badge porte son nom, sa description et sa règle
/// ([isEarnedBy]). L'icône est ajoutée dans la couche presentation
/// (`game_badge_ui.dart`), car le domain ne dépend pas de Flutter.
enum GameBadge {
  firstTreasure('Premier trésor', 'Terminer une aventure.'),
  explorer('Explorateur', 'Obtenir un certificat (toutes les étapes).'),
  noHint('Sans indice', 'Finir une aventure sans aucun indice.'),
  fast('Rapide', 'Finir une aventure en moins d’une heure.'),
  traveler('Grand voyageur', 'Terminer 3 aventures différentes.');

  const GameBadge(this.label, this.description);

  /// Nom affiché sous le badge.
  final String label;

  /// Ce qu'il faut faire pour gagner le badge.
  final String description;

  /// Temps maximum pour le badge « Rapide ».
  static const Duration fastLimit = Duration(hours: 1);

  /// Nombre d'aventures différentes pour le badge « Grand voyageur ».
  static const int travelerCount = 3;

  /// Vrai si les parties terminées [results] font gagner ce badge.
  bool isEarnedBy(List<GameResult> results) {
    // Une aventure « réussie » : toutes ses étapes validées (règle 10).
    final complete = results.where((result) => result.allStepsSolved);
    return switch (this) {
      GameBadge.firstTreasure => results.isNotEmpty,
      GameBadge.explorer => complete.isNotEmpty,
      GameBadge.noHint => complete.any((result) => result.hintsUsed == 0),
      GameBadge.fast => complete.any((result) => result.duration < fastLimit),
      GameBadge.traveler =>
        results.map((result) => result.adventureId).toSet().length >=
            travelerCount,
    };
  }
}
