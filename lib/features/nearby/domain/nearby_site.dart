import 'package:equatable/equatable.dart';

import '../../../core/utils/geo_utils.dart';

/// Un lieu géolocalisé sur Wikipédia, près du joueur.
class NearbySite extends Equatable {
  const NearbySite({
    required this.pageId,
    required this.title,
    required this.position,
    required this.distanceMeters,
  });

  final int pageId;

  /// Titre de la page Wikipédia (sert aussi à lire son résumé).
  final String title;
  final LatLon position;

  /// Distance au joueur, en mètres (donnée par Wikipédia).
  final double distanceMeters;

  @override
  List<Object?> get props => [pageId, title, position, distanceMeters];
}
