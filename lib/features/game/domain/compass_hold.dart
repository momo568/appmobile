import '../../adventures/domain/entities/challenge.dart';

/// Règles du défi `compass`, ajoutées au [CompassChallenge] d'Oumaima
/// par une **extension** (on ne modifie pas son fichier).
extension CompassChallengeRules on CompassChallenge {
  /// Écart entre [heading] et le cap visé, en degrés (de 0 à 180).
  ///
  /// On passe par le plus court chemin : entre 350° et 10°, l'écart
  /// est de 20°, pas de 340°.
  double offsetFrom(double heading) {
    final difference = (heading - targetHeading).abs() % 360;
    return difference > 180 ? 360 - difference : difference;
  }

  /// Vrai si [heading] est dans `targetHeading ± tolerance`.
  bool isOnTarget(double heading) => offsetFrom(heading) <= tolerance;

  /// Temps à tenir le bon cap.
  Duration get holdDuration => Duration(seconds: holdSeconds);
}

/// Chronomètre du défi boussole : le cap doit rester bon pendant
/// `holdSeconds` secondes **sans interruption**.
///
/// Logique pure (l'heure est passée en paramètre) : testée sans
/// boussole et sans attendre de vraies secondes.
class CompassHold {
  CompassHold(this.challenge);

  final CompassChallenge challenge;

  /// Heure où le joueur a trouvé le bon cap (`null` : pas sur le cap).
  DateTime? _onTargetSince;

  /// Vrai si la dernière mesure était dans le bon cap.
  bool get isOnTarget => _onTargetSince != null;

  /// Nouvelle mesure de la boussole, reçue à l'heure [now].
  void update(double heading, DateTime now) {
    if (challenge.isOnTarget(heading)) {
      // On garde l'heure de la première bonne mesure.
      _onTargetSince ??= now;
    } else {
      // Le joueur a bougé : le chronomètre repart de zéro.
      _onTargetSince = null;
    }
  }

  /// Avancement, de 0 (pas sur le cap) à 1 (temps atteint).
  double progress(DateTime now) {
    final since = _onTargetSince;
    if (since == null) return 0;
    final held = now.difference(since).inMilliseconds;
    final needed = challenge.holdDuration.inMilliseconds;
    if (needed <= 0) return 1;
    return (held / needed).clamp(0, 1).toDouble();
  }

  /// Vrai quand le cap a été tenu assez longtemps.
  bool isComplete(DateTime now) => progress(now) >= 1;
}
