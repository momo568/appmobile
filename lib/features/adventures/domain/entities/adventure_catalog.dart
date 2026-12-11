import 'package:equatable/equatable.dart';

import 'adventure.dart';

/// La liste des aventures, avec sa provenance.
final class AdventureCatalog extends Equatable {
  const AdventureCatalog({required this.adventures, required this.isOffline});

  final List<Adventure> adventures;

  /// `true` si le réseau a échoué et que la copie locale a été chargée :
  /// l'écran affiche alors le bandeau « Données hors connexion ».
  final bool isOffline;

  @override
  List<Object?> get props => [adventures, isOffline];
}
