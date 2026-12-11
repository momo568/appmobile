import '../domain/place.dart';

/// [Place] lu depuis le JSON de l'API Wikipédia (ou depuis le cache Hive).
class PlaceModel extends Place {
  const PlaceModel({
    required super.title,
    required super.extract,
    super.thumbnailUrl,
    super.coordinates,
  });

  /// Lit la réponse de `/page/summary/<titre>`.
  /// `thumbnail` et `coordinates` sont absents sur certaines pages.
  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'] as Map<String, dynamic>?;
    final coordinates = json['coordinates'] as Map<String, dynamic>?;

    return PlaceModel(
      title: json['title'] as String,
      extract: json['extract'] as String? ?? '',
      thumbnailUrl: thumbnail?['source'] as String?,
      coordinates: coordinates == null
          ? null
          : (
              // num : l'API peut renvoyer 35 (int) ou 35.24 (double).
              lat: (coordinates['lat'] as num).toDouble(),
              lon: (coordinates['lon'] as num).toDouble(),
            ),
    );
  }

  /// Même forme que la réponse de Wikipédia : le cache se relit avec [fromJson].
  Map<String, dynamic> toJson() {
    final position = coordinates;
    return {
      'title': title,
      'extract': extract,
      if (thumbnailUrl != null) 'thumbnail': {'source': thumbnailUrl},
      if (position != null)
        'coordinates': {'lat': position.lat, 'lon': position.lon},
    };
  }
}
