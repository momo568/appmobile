import 'package:equatable/equatable.dart';

import '../../../core/utils/geo_utils.dart';

/// Présentation d'un lieu, tirée de Wikipédia.
class Place extends Equatable {
  const Place({
    required this.title,
    required this.extract,
    this.thumbnailUrl,
    this.coordinates,
  });

  final String title;

  /// Résumé en quelques phrases.
  final String extract;

  /// Photo du lieu, si la page Wikipédia en a une.
  final String? thumbnailUrl;

  /// Position du lieu, si la page Wikipédia la donne.
  final LatLon? coordinates;

  @override
  List<Object?> get props => [title, extract, thumbnailUrl, coordinates];
}
