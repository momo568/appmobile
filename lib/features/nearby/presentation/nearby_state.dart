import 'package:equatable/equatable.dart';

import '../domain/nearby_site.dart';

/// États de l'écran « Sites à proximité ».
///
/// `sealed` : l'écran fait un `switch` exhaustif sur ces 4 cas.
sealed class NearbyState extends Equatable {
  const NearbyState();

  @override
  List<Object?> get props => [];
}

/// Recherche de la position, puis des sites.
final class NearbySearching extends NearbyState {
  const NearbySearching();
}

/// Des sites ont été trouvés (du plus proche au plus loin).
final class NearbyLoaded extends NearbyState {
  const NearbyLoaded(this.sites);

  final List<NearbySite> sites;

  @override
  List<Object?> get props => [sites];
}

/// Aucun site dans le rayon de recherche.
final class NearbyEmpty extends NearbyState {
  const NearbyEmpty();
}

/// Position introuvable ou réseau en panne : [message] dit quoi faire.
final class NearbyError extends NearbyState {
  const NearbyError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
