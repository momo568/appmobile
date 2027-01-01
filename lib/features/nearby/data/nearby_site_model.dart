import '../domain/nearby_site.dart';

/// [NearbySite] lu depuis une réponse de la géorecherche Wikipédia.
///
/// Une entrée ressemble à :
/// `{"pageid": 123, "title": "Sbeïtla", "lat": 35.24, "lon": 9.12, "dist": 420.5}`
abstract final class NearbySiteModel {
  /// Le site décrit par [json], ou `null` si un champ manque.
  static NearbySite? fromJson(
    Map<String, dynamic> json, {
    String language = 'fr',
  }) {
    // Pattern matching : on vérifie les champs et leur type en une fois.
    return switch (json) {
      {
        'pageid': final int pageId,
        'title': final String title,
        'lat': final num lat,
        'lon': final num lon,
        'dist': final num dist,
      } =>
        NearbySite(
          pageId: pageId,
          title: title,
          position: (lat: lat.toDouble(), lon: lon.toDouble()),
          distanceMeters: dist.toDouble(),
          language: language,
        ),
      _ => null,
    };
  }

  /// Toute la réponse : `{"query": {"geosearch": [ … ]}}`.
  /// Les entrées incomplètes sont ignorées.
  static List<NearbySite> listFromJson(
    Map<String, dynamic> json, {
    String language = 'fr',
  }) {
    final results = switch (json) {
      {'query': {'geosearch': final List<dynamic> list}} => list,
      _ => const <dynamic>[],
    };
    return [
      for (final entry in results)
        if (entry is Map<String, dynamic>) ?fromJson(entry, language: language),
    ];
  }
}
