import 'dart:async';

import '../../../core/services/location_service.dart';
import '../../../core/utils/geo_utils.dart';

/// Résultat de la recherche de position d'un souvenir.
///
/// Sealed class : l'écran fait un `switch` exhaustif sur les deux cas.
sealed class LocateResult {
  const LocateResult();
}

/// Position trouvée : le souvenir sera placé ici sur la carte.
final class PositionFound extends LocateResult {
  const PositionFound(this.position);

  final LatLon position;
}

/// Pas de position : [message] dit pourquoi, en français.
final class PositionNotFound extends LocateResult {
  const PositionNotFound(this.message);

  final String message;
}

/// Trouve la position actuelle du joueur pour un nouveau souvenir.
///
/// Il passe par le contrat [LocationService] : dans les tests, on lui
/// donne un faux GPS.
class MemoryLocator {
  const MemoryLocator(
    this._location, {
    this.timeout = const Duration(seconds: 10),
    this.maxAccuracy = 50,
    this.acceptLastKnown = false,
  });

  final LocationService _location;

  /// Temps maximum pour trouver une position.
  final Duration timeout;

  /// Une position moins précise (en mètres) est ignorée : le souvenir
  /// serait mal placé sur la carte.
  final double maxAccuracy;

  /// `true` : si le GPS ne répond pas, on prend la dernière position connue
  /// du téléphone. `false` pour un souvenir : il serait mal placé.
  final bool acceptLastKnown;

  Future<LocateResult> locate() async {
    try {
      // Permission demandée au moment où elle sert.
      final access = await _location.requestAccess();
      final refused = switch (access) {
        LocationAccess.granted => null,
        LocationAccess.denied =>
          'Position refusée : le souvenir sera enregistré sans position.',
        LocationAccess.deniedForever =>
          'Position bloquée. Autorise-la dans les réglages du téléphone.',
        LocationAccess.serviceDisabled =>
          'Le GPS est désactivé. Active la localisation du téléphone.',
      };
      if (refused != null) return PositionNotFound(refused);

      // Première position assez précise, avant la fin de [timeout].
      final fix = await _location
          .positions()
          .firstWhere((fix) => fix.accuracy <= maxAccuracy)
          .timeout(timeout);
      return PositionFound(fix.position);
    } on TimeoutException {
      return _fallback();
    } on StateError {
      // Le flux s'est fermé sans position assez précise.
      return _fallback();
    } on Exception {
      // Erreur du GPS du téléphone (package geolocator).
      return _fallback();
    }
  }

  /// Le GPS n'a rien donné : dernière position connue, si c'est permis.
  Future<LocateResult> _fallback() async {
    if (!acceptLastKnown) return const PositionNotFound(_notFound);
    try {
      final fix = await _location.lastKnown();
      if (fix != null) return PositionFound(fix.position);
    } on Exception {
      // Le téléphone refuse : on affiche le message habituel.
    }
    return const PositionNotFound(_notFound);
  }

  static const _notFound =
      'Position introuvable pour l’instant. Réessaie dehors, à découvert.';
}
