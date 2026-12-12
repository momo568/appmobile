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
  });

  final LocationService _location;

  /// Temps maximum pour trouver une position.
  final Duration timeout;

  /// Une position moins précise (en mètres) est ignorée : le souvenir
  /// serait mal placé sur la carte.
  final double maxAccuracy;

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

      // Première position assez précise, en 10 secondes au plus.
      final fix = await _location
          .positions()
          .firstWhere((fix) => fix.accuracy <= maxAccuracy)
          .timeout(timeout);
      return PositionFound(fix.position);
    } on TimeoutException {
      return const PositionNotFound(_notFound);
    } on StateError {
      // Le flux s'est fermé sans position assez précise.
      return const PositionNotFound(_notFound);
    } on Exception {
      // Erreur du GPS du téléphone (package geolocator).
      return const PositionNotFound(_notFound);
    }
  }

  static const _notFound =
      'Position introuvable pour l’instant. Réessaie dehors, à découvert.';
}
