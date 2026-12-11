import 'package:hive/hive.dart';

import 'place_model.dart';

/// Un lieu en cache et sa date d'enregistrement (record Dart).
typedef CachedPlace = ({PlaceModel place, DateTime savedAt});

/// Cache des résumés Wikipédia dans une boîte Hive.
///
/// Chaque entrée est une `Map` simple : `{'savedAt': ..., 'place': {...}}`.
class PlaceLocalDataSource {
  PlaceLocalDataSource(this._box);

  /// Nom de la boîte Hive, ouverte dans `main.dart`.
  static const String boxName = 'places_cache';

  final Box<dynamic> _box;

  /// Lieu en cache pour [wikiTitle], ou `null` s'il n'y en a pas.
  CachedPlace? read(String wikiTitle) {
    final entry = _box.get(wikiTitle);
    if (entry is! Map) return null;
    // Hive relit les Map en Map<dynamic, dynamic> : on les convertit.
    final placeJson = Map<String, dynamic>.from(entry['place'] as Map);
    final thumbnail = placeJson['thumbnail'];
    if (thumbnail is Map) {
      placeJson['thumbnail'] = Map<String, dynamic>.from(thumbnail);
    }
    final coordinates = placeJson['coordinates'];
    if (coordinates is Map) {
      placeJson['coordinates'] = Map<String, dynamic>.from(coordinates);
    }
    return (
      place: PlaceModel.fromJson(placeJson),
      savedAt: DateTime.parse(entry['savedAt'] as String),
    );
  }

  /// Enregistre [place] avec sa date d'enregistrement.
  Future<void> save(String wikiTitle, PlaceModel place, DateTime savedAt) {
    return _box.put(wikiTitle, {
      'savedAt': savedAt.toIso8601String(),
      'place': place.toJson(),
    });
  }
}
