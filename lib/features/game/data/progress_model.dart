import '../domain/progress.dart';

/// [Progress] convertie en `Map` pour Hive (et relue depuis Hive).
class ProgressModel extends Progress {
  const ProgressModel({
    required super.adventureId,
    required super.currentStepIndex,
    required super.solvedSteps,
    required super.hintsUsed,
    required super.totalHintsUsed,
    required super.letters,
    required super.score,
    required super.startedAt,
  });

  /// Copie d'une progression du domain, pour pouvoir la sauvegarder.
  factory ProgressModel.fromEntity(Progress progress) {
    return ProgressModel(
      adventureId: progress.adventureId,
      currentStepIndex: progress.currentStepIndex,
      solvedSteps: progress.solvedSteps,
      hintsUsed: progress.hintsUsed,
      totalHintsUsed: progress.totalHintsUsed,
      letters: progress.letters,
      score: progress.score,
      startedAt: progress.startedAt,
    );
  }

  /// Hive relit les listes en `List<dynamic>` : on les reconvertit.
  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      adventureId: json['adventureId'] as String,
      currentStepIndex: json['currentStepIndex'] as int,
      solvedSteps: List<int>.from(json['solvedSteps'] as List),
      hintsUsed: json['hintsUsed'] as int,
      totalHintsUsed: json['totalHintsUsed'] as int,
      letters: List<String>.from(json['letters'] as List),
      score: json['score'] as int,
      startedAt: DateTime.parse(json['startedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'adventureId': adventureId,
      'currentStepIndex': currentStepIndex,
      'solvedSteps': solvedSteps,
      'hintsUsed': hintsUsed,
      'totalHintsUsed': totalHintsUsed,
      'letters': letters,
      'score': score,
      'startedAt': startedAt.toIso8601String(),
    };
  }
}
