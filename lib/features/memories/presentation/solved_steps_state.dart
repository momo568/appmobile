import 'package:equatable/equatable.dart';

import '../../../core/utils/geo_utils.dart';
import '../domain/adventure_on_map.dart';
import '../domain/solved_step.dart';

/// Les aventures de la carte, et celle que le joueur regarde.
final class SolvedStepsState extends Equatable {
  const SolvedStepsState({this.adventures = const [], this.selectedId});

  /// Aventures jouées (vide au départ).
  final List<AdventureOnMap> adventures;

  /// Aventure choisie avec les pastilles. `null` = toutes.
  final String? selectedId;

  /// Toutes les étapes réussies : un drapeau chacune.
  List<SolvedStep> get steps => [
    for (final adventure in adventures) ...adventure.steps,
  ];

  /// Les points à cadrer : les étapes de l'aventure choisie, ou sa ville
  /// si aucune étape n'est réussie. `null` = montrer toute la carte.
  List<LatLon>? get focus {
    for (final adventure in adventures) {
      if (adventure.id != selectedId) continue;
      if (adventure.steps.isEmpty) return [adventure.location];
      return [for (final step in adventure.steps) step.position];
    }
    return null;
  }

  @override
  List<Object?> get props => [adventures, selectedId];
}
