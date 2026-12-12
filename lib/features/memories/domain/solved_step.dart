import 'package:equatable/equatable.dart';

import '../../../core/utils/geo_utils.dart';

/// Une étape réussie, affichée sur la carte des souvenirs.
class SolvedStep extends Equatable {
  const SolvedStep({
    required this.adventureId,
    required this.adventureTitle,
    required this.order,
    required this.name,
    required this.position,
  });

  final String adventureId;
  final String adventureTitle;

  /// Numéro de l'étape dans l'aventure (1, 2, 3…).
  final int order;
  final String name;
  final LatLon position;

  @override
  List<Object?> get props => [adventureId, order, name, position];
}
