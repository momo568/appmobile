/// Règle de gestion n° 12 : un résumé Wikipédia reste en cache 7 jours.
abstract final class PlaceCachePolicy {
  static const Duration maxAge = Duration(days: 7);

  /// Vrai si une donnée enregistrée à [savedAt] est encore utilisable à [now].
  static bool isFresh({required DateTime savedAt, required DateTime now}) {
    return now.difference(savedAt) < maxAge;
  }
}
