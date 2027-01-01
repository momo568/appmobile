import 'package:equatable/equatable.dart';

import '../../../core/utils/geo_utils.dart';
import 'solved_step.dart';

/// Une aventure à montrer sur la carte : sa ville et ses étapes réussies.
class AdventureOnMap extends Equatable {
  const AdventureOnMap({
    required this.id,
    required this.city,
    required this.location,
    required this.steps,
  });

  final String id;

  /// Nom de la ville, dans la langue choisie (pastille de la carte).
  final String city;

  /// Position du site, utile si aucune étape n'est encore réussie.
  final LatLon location;

  /// Étapes réussies, dans l'ordre du parcours (peut être vide).
  final List<SolvedStep> steps;

  @override
  List<Object?> get props => [id, city, location, steps];
}
