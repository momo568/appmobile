import 'package:equatable/equatable.dart';

import '../../../core/services/location_service.dart';
import '../../../core/utils/geo_utils.dart';

/// État de l'étape en cours, vu depuis la position du joueur.
///
/// `sealed` : l'écran de jeu fait un `switch` exhaustif dessus
/// (texte du bouton, message « Tout près ! », etc.).
sealed class StepState extends Equatable {
  const StepState();

  @override
  List<Object?> get props => [];
}

/// Le joueur est loin (100 m ou plus). [distance] vaut `null` tant
/// qu'aucune position GPS assez précise n'est arrivée.
final class StepLocked extends StepState {
  const StepLocked({this.distance});

  final double? distance;

  @override
  List<Object?> get props => [distance];
}

/// Le joueur est tout près (moins de 100 m), mais pas encore arrivé.
final class StepNearby extends StepState {
  const StepNearby({required this.distance});

  final double distance;

  @override
  List<Object?> get props => [distance];
}

/// Le joueur est sur le lieu (moins de 30 m) : le défi est ouvert.
final class StepUnlocked extends StepState {
  const StepUnlocked({required this.distance});

  final double distance;

  @override
  List<Object?> get props => [distance];
}

/// L'étape est réussie (défi validé).
final class StepSolved extends StepState {
  const StepSolved();
}

/// Règles de déblocage d'une étape (règle 1 du cahier des charges).
abstract final class StepRules {
  /// En dessous de cette distance (en mètres), l'étape est débloquée.
  static const double unlockRadius = 30;

  /// En dessous de cette distance, le joueur est « tout près ».
  static const double nearbyRadius = 100;

  /// Une position moins précise que cela est ignorée : avec 50 m
  /// d'incertitude, on ne sait pas si le joueur est vraiment arrivé.
  static const double maxAccuracy = 30;

  /// État de l'étape située en [target] pour la position [fix],
  /// ou `null` si la position n'est pas assez précise (à ignorer).
  static StepState? evaluate(LocationFix fix, LatLon target) {
    if (fix.accuracy > maxAccuracy) return null;
    final distance = GeoUtils.distanceMeters(fix.position, target);
    if (distance < unlockRadius) return StepUnlocked(distance: distance);
    if (distance < nearbyRadius) return StepNearby(distance: distance);
    return StepLocked(distance: distance);
  }
}
