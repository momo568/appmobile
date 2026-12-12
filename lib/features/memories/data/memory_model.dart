import '../domain/memory.dart';

/// Conversion d'un [Memory] en `Map` simple pour Hive, et inversement.
///
/// Convention du projet : pas de génération de code Hive, on range
/// des `Map` de textes et de nombres.
abstract final class MemoryModel {
  static Map<String, dynamic> toJson(Memory memory) {
    final position = memory.position;
    return {
      'id': memory.id,
      'createdAt': memory.createdAt.toIso8601String(),
      'title': memory.title,
      'note': memory.note,
      'photoPath': memory.photoPath,
      'audioPath': memory.audioPath,
      'lat': position?.lat,
      'lon': position?.lon,
      'adventureId': memory.adventureId,
      'stepName': memory.stepName,
    };
  }

  static Memory fromJson(Map<dynamic, dynamic> json) {
    final lat = json['lat'];
    final lon = json['lon'];
    return Memory(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      title: json['title'] as String? ?? '',
      note: json['note'] as String?,
      photoPath: json['photoPath'] as String?,
      audioPath: json['audioPath'] as String?,
      // Position seulement si les deux nombres sont là.
      position: lat is num && lon is num
          ? (lat: lat.toDouble(), lon: lon.toDouble())
          : null,
      adventureId: json['adventureId'] as String?,
      stepName: json['stepName'] as String?,
    );
  }
}
