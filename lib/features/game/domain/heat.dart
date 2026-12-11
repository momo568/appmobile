/// Jeu « chaud / froid » (règle 13) : plus le joueur est près du lieu,
/// plus les vibrations sont rapprochées.
///
/// Enum amélioré : chaque niveau a son texte et son rythme de vibration.
enum Heat {
  /// Plus de 200 m : aucune vibration.
  cold('Froid…', null),

  /// De 100 à 200 m : vibrations lentes.
  warm('Tu chauffes !', Duration(milliseconds: 2500)),

  /// De 30 à 100 m : vibrations rapides.
  hot('Tu brûles !', Duration(milliseconds: 900)),

  /// Moins de 30 m : arrivé, l'étape se débloque.
  arrived('Tu y es !', null);

  const Heat(this.label, this.pulseInterval);

  /// Texte affiché sous la jauge (« Tu chauffes ! »).
  final String label;

  /// Temps entre deux vibrations, `null` pour aucune vibration répétée.
  final Duration? pulseInterval;

  /// Niveau de chaleur pour une distance en mètres.
  static Heat fromDistance(double meters) {
    if (meters < 30) return arrived;
    if (meters < 100) return hot;
    if (meters <= 200) return warm;
    return cold;
  }

  /// Distance (en mètres) où la jauge est tout à gauche (« Froid »).
  static const double gaugeFar = 300;

  /// Position du curseur sur la jauge : 0 (froid, 300 m ou plus)
  /// à 1 (brûlant, 30 m ou moins).
  static double gaugeLevel(double meters) {
    final level = (gaugeFar - meters) / (gaugeFar - 30);
    return level.clamp(0, 1).toDouble();
  }
}
