import 'dart:convert';

/// Petites méthodes pour lire un objet JSON sans risque.
///
/// Si un champ manque ou n'a pas le bon type, on lance une
/// [FormatException] avec un message clair (au lieu d'un plantage).
/// Le repository l'attrape et passe à la copie locale.
extension JsonReader on Map<String, dynamic> {
  /// Champ obligatoire du type [T].
  T read<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw FormatException('Champ « $key » manquant ou invalide.');
  }

  /// Champ facultatif : `null` s'il est absent.
  T? readOptional<T>(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is T) return value;
    throw FormatException('Champ « $key » invalide.');
  }

  /// Nombre décimal : le JSON peut contenir `0` (entier) ou `35.24`.
  double readDouble(String key) => read<num>(key).toDouble();

  /// Liste de textes, par exemple les réponses acceptées.
  List<String> readStringList(String key) {
    return [
      for (final item in read<List<dynamic>>(key))
        if (item is String)
          item
        else
          throw FormatException('Liste « $key » invalide.'),
    ];
  }

  /// Objet JSON imbriqué.
  Map<String, dynamic> readObject(String key) =>
      read<Map<String, dynamic>>(key);

  /// Liste d'objets JSON, par exemple les étapes.
  List<Map<String, dynamic>> readObjectList(String key) {
    return [
      for (final item in read<List<dynamic>>(key))
        if (item is Map<String, dynamic>)
          item
        else
          throw FormatException('Liste « $key » invalide.'),
    ];
  }
}

/// Transforme une réponse brute (texte ou objet déjà décodé) en objet JSON.
///
/// Selon le serveur, `dio` renvoie soit une `Map`, soit le texte du fichier.
Map<String, dynamic> decodeJsonObject(Object? data) {
  final decoded = data is String ? jsonDecode(data) : data;
  if (decoded is Map<String, dynamic>) return decoded;
  throw const FormatException("La réponse n'est pas un objet JSON.");
}
