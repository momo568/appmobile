/// Adresses des API et réglages réseau, regroupés au même endroit.
///
/// `abstract final` : la classe ne peut être ni instanciée ni étendue,
/// elle sert seulement à ranger des constantes.
abstract final class ApiConfig {
  /// JSON des aventures hébergé sur GitHub Pages.
  /// Adresse provisoire : à remplacer quand le dépôt `kenz-data` sera publié.
  static const String adventuresUrl =
      'https://momo568.github.io/kenz-data/adventures.json';

  /// Copie locale du JSON, utilisée si le réseau échoue.
  static const String localAdventuresAsset = 'assets/data/adventures.json';

  /// Résumé d'une page Wikipédia : `<wikipediaSummaryUrl>/<titre>`.
  static const String wikipediaSummaryUrl =
      'https://fr.wikipedia.org/api/rest_v1/page/summary';

  /// Prévisions météo Open-Meteo (gratuit, sans clé).
  static const String openMeteoForecastUrl =
      'https://api.open-meteo.com/v1/forecast';

  /// En-tête qui identifie l'application auprès des API (demandé par Wikipédia).
  static const String userAgent = 'Kenz/1.0 (projet etudiant SESAME)';

  /// Temps d'attente maximum d'une requête.
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
