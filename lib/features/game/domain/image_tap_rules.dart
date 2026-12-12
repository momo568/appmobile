import '../../adventures/domain/entities/challenge.dart';

/// Règle du défi `imageTap` : le toucher est-il dans le cercle cible ?
///
/// Toutes les valeurs sont **relatives** (de 0 à 1) : `x = 0,5` veut dire
/// « au milieu de la largeur », quelle que soit la taille de l'écran.
extension ImageTapChallengeRules on ImageTapChallenge {
  /// Vrai si le point touché ([x], [y]) est dans le cercle de centre
  /// (`targetX`, `targetY`) et de rayon `radius`.
  bool accepts(double x, double y) {
    final dx = x - targetX;
    final dy = y - targetY;
    // Pythagore, sans racine carrée : dx² + dy² ≤ rayon².
    return dx * dx + dy * dy <= radius * radius;
  }
}
