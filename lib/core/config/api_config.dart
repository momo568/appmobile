/// Adresses des API et réglages réseau, regroupés au même endroit.
///
/// `abstract final` : la classe ne peut être ni instanciée ni étendue,
/// elle sert seulement à ranger des constantes.
abstract final class ApiConfig {
  /// JSON des aventures, notre API hébergée sur GitHub Pages (dépôt `kenz-data`).
  static const String adventuresUrl =
      'https://momo568.github.io/kenz-data/adventures.json';

  /// Copie locale du JSON, utilisée si le réseau échoue.
  static const String localAdventuresAsset = 'assets/data/adventures.json';

  /// Résumé d'une page Wikipédia dans la langue [language] (`fr`, `en`, `ar`) :
  /// `<wikipediaSummaryUrl('fr')>/<titre>`.
  static String wikipediaSummaryUrl(String language) =>
      'https://$language.wikipedia.org/api/rest_v1/page/summary';

  /// API Wikipédia « action » dans la langue [language] : la géorecherche
  /// (pages autour d'un point).
  static String wikipediaApiUrl(String language) =>
      'https://$language.wikipedia.org/w/api.php';

  /// Prévisions météo Open-Meteo (gratuit, sans clé).
  static const String openMeteoForecastUrl =
      'https://api.open-meteo.com/v1/forecast';

  /// En-tête qui identifie l'application auprès des API (demandé par Wikipédia).
  static const String userAgent = 'Kenz/1.0 (projet etudiant SESAME)';

  /// Temps d'attente maximum d'une requête.
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
