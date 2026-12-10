import 'place.dart';

/// Contrat pour obtenir la présentation Wikipédia d'un lieu.
abstract interface class PlaceRepository {
  /// Renvoie le résumé de la page [wikiTitle] (par exemple « Sbeïtla »).
  /// Lève une `Failure` si le lieu ne peut pas être chargé.
  Future<Place> getPlace(String wikiTitle);
}
