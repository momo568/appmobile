import 'package:equatable/equatable.dart';

import '../../domain/entities/adventure.dart';
import '../../domain/entities/adventure_filter.dart';

/// État de l'écran « Aventures ».
///
/// `sealed` : l'écran fait un `switch` exhaustif sur ces 5 cas.
/// Si on ajoute un état, le compilateur signale les écrans à compléter.
sealed class AdventuresState extends Equatable {
  const AdventuresState();

  @override
  List<Object?> get props => const [];
}

/// Avant le premier chargement.
final class AdventuresInitial extends AdventuresState {
  const AdventuresInitial();
}

/// Chargement en cours (réseau, puis copie locale si besoin).
final class AdventuresLoading extends AdventuresState {
  const AdventuresLoading();
}

/// Les aventures sont là.
final class AdventuresLoaded extends AdventuresState {
  const AdventuresLoaded({
    required this.adventures,
    required this.isOffline,
    this.filter = const AdventureFilter(),
  });

  /// Toutes les aventures, sans filtre.
  final List<Adventure> adventures;

  /// Affiche le bandeau « Données hors connexion ».
  final bool isOffline;

  final AdventureFilter filter;

  /// Les aventures qui passent les filtres choisis.
  List<Adventure> get visibleAdventures =>
      adventures.where(filter.matches).toList();

  /// Villes proposées dans les filtres, sans doublon, triées.
  List<String> get cities =>
      ({for (final adventure in adventures) adventure.city}.toList()..sort());

  AdventuresLoaded copyWith({AdventureFilter? filter}) {
    return AdventuresLoaded(
      adventures: adventures,
      isOffline: isOffline,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [adventures, isOffline, filter];
}

/// Le fichier a été lu, mais il ne contient aucune aventure.
final class AdventuresEmpty extends AdventuresState {
  const AdventuresEmpty({required this.isOffline});

  final bool isOffline;

  @override
  List<Object?> get props => [isOffline];
}

/// Ni le réseau ni la copie locale n'ont marché.
final class AdventuresError extends AdventuresState {
  const AdventuresError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
