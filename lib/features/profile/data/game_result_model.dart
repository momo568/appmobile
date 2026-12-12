import '../../game/domain/game_result.dart';

/// Conversion d'un [GameResult] en `Map` pour Hive, et inversement.
///
/// Les dates sont gardées en texte ISO 8601 et la durée en secondes :
/// Hive range ces types simples sans adaptateur.
abstract final class GameResultModel {
  static Map<String, Object?> toJson(GameResult result) => {
    'adventureId': result.adventureId,
    'adventureTitle': result.adventureTitle,
    'score': result.score,
    'durationSeconds': result.duration.inSeconds,
    'letters': result.letters,
    'solvedSteps': result.solvedSteps,
    'totalSteps': result.totalSteps,
    'finishedAt': result.finishedAt.toIso8601String(),
    'hintsUsed': result.hintsUsed,
  };

  /// Lève une erreur si un champ obligatoire manque ou a le mauvais type.
  static GameResult fromJson(Map<dynamic, dynamic> json) {
    final letters = json['letters'];
    return GameResult(
      adventureId: json['adventureId'] as String,
      adventureTitle: json['adventureTitle'] as String,
      score: json['score'] as int,
      duration: Duration(seconds: json['durationSeconds'] as int),
      letters: letters is List ? letters.whereType<String>().toList() : [],
      solvedSteps: json['solvedSteps'] as int,
      totalSteps: json['totalSteps'] as int,
      finishedAt: DateTime.parse(json['finishedAt'] as String),
      hintsUsed: json['hintsUsed'] as int? ?? 0,
    );
  }
}
