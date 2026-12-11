import '../../domain/entities/adventure.dart';
import 'adventure_step_model.dart';
import 'json_reader.dart';

/// Une aventure lue depuis le JSON (notre API ou la copie locale).
class AdventureModel extends Adventure {
  const AdventureModel({
    required super.id,
    required super.title,
    required super.city,
    required super.governorate,
    required super.difficulty,
    required super.durationMinutes,
    required super.wikiTitle,
    required super.location,
    required super.image,
    required super.description,
    required super.secretCode,
    required super.coordsVerified,
    required super.steps,
    super.imageCredit,
  });

  factory AdventureModel.fromJson(Map<String, dynamic> json) {
    final steps = [
      for (final step in json.readObjectList('steps'))
        AdventureStepModel.fromJson(step),
    ];
    // On ne fait pas confiance à l'ordre du fichier : on trie par `order`.
    steps.sort((a, b) => a.order.compareTo(b.order));

    return AdventureModel(
      id: json.read<String>('id'),
      title: json.read<String>('title'),
      city: json.read<String>('city'),
      governorate: json.read<String>('governorate'),
      difficulty: _parseDifficulty(json.read<String>('difficulty')),
      durationMinutes: json.read<int>('durationMinutes'),
      wikiTitle: json.read<String>('wikiTitle'),
      location: (lat: json.readDouble('lat'), lon: json.readDouble('lon')),
      image: json.read<String>('image'),
      imageCredit: json.readOptional<String>('imageCredit'),
      description: json.read<String>('description'),
      secretCode: json.read<String>('secretCode'),
      coordsVerified: json.read<bool>('coordsVerified'),
      steps: steps,
    );
  }

  /// Lit tout le fichier `adventures.json` : `{ "version": 2, "adventures": [...] }`.
  static List<AdventureModel> listFromJson(Map<String, dynamic> json) {
    return [
      for (final adventure in json.readObjectList('adventures'))
        AdventureModel.fromJson(adventure),
    ];
  }

  /// `"medium"` dans le JSON → [Difficulty.medium].
  static Difficulty _parseDifficulty(String raw) {
    final difficulty = Difficulty.values.asNameMap()[raw];
    if (difficulty == null) {
      throw FormatException('Difficulté inconnue : « $raw ».');
    }
    return difficulty;
  }
}
