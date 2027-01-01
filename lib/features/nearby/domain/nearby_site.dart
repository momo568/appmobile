import 'package:equatable/equatable.dart';

import '../../../core/utils/geo_utils.dart';

/// Un lieu géolocalisé sur Wikipédia, près du joueur.
class NearbySite extends Equatable {
  const NearbySite({
    required this.pageId,
    required this.title,
    required this.position,
    required this.distanceMeters,
    this.language = 'fr',
  });

  final int pageId;

  /// Titre de la page Wikipédia.
  final String title;
  final LatLon position;

  /// Distance au joueur, en mètres (donnée par Wikipédia).
  final double distanceMeters;

  /// Langue de la page : `fr`, `en` ou `ar`.
  final String language;

  /// Titre pour lire le résumé de la page : « Sbeïtla » en français,
  /// « en:Sbeitla » dans une autre langue.
  String get wikiTitle => language == 'fr' ? title : '$language:$title';

  @override
  List<Object?> get props => [
    pageId,
    title,
    position,
    distanceMeters,
    language,
  ];
}
