import 'step_state.dart';

/// Règle 14 : une notification quand l'étape en cours est à moins
/// de 50 m.
///
/// Une seule notification par étape : le GPS envoie une position
/// toutes les secondes, on ne veut pas prévenir le joueur à chaque fois.
class NearbyAlert {
  /// En dessous de cette distance (en mètres), on prévient le joueur.
  static const double radius = 50;

  /// Texte de la notification. Il ne donne pas le nom du lieu :
  /// c'est au joueur de le deviner avec l'énigme.
  static const String title = 'Tu y es presque !';
  static const String body =
      'Le prochain lieu est à moins de 50 m. Ouvre Kenz pour le trouver.';

  /// Numéro de la dernière étape pour laquelle on a prévenu.
  int? _notifiedStep;

  /// `true` s'il faut prévenir le joueur pour l'étape [stepIndex],
  /// dans l'état [state]. Ne renvoie `true` qu'une fois par étape.
  bool shouldNotify({required int stepIndex, required StepState state}) {
    final distance = switch (state) {
      StepLocked(:final distance) => distance,
      StepNearby(:final distance) => distance,
      StepUnlocked(:final distance) => distance,
      StepSolved() => null,
    };
    // Pas de position, ou encore trop loin.
    if (distance == null || distance >= radius) return false;
    // Déjà prévenu pour cette étape.
    if (stepIndex == _notifiedStep) return false;
    _notifiedStep = stepIndex;
    return true;
  }
}
