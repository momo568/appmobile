import 'package:equatable/equatable.dart';

import 'game_result.dart';

/// Certificat d'explorateur, remis à la fin d'une aventure.
///
/// Règle 10 : il n'est délivré que si **toutes** les étapes sont validées.
/// On le crée donc avec [Certificate.fromResult], qui renvoie `null` sinon.
///
/// Ses textes dépendent de la langue : ils sont dans la couche presentation
/// (`certificate_texts.dart`).
final class Certificate extends Equatable {
  const Certificate({
    required this.adventureTitle,
    required this.code,
    required this.score,
    required this.duration,
    required this.steps,
    required this.date,
  });

  /// Le certificat de [result], ou `null` s'il manque des étapes.
  static Certificate? fromResult(GameResult result) {
    if (!result.allStepsSolved) return null;
    return Certificate(
      adventureTitle: result.adventureTitle,
      code: result.code,
      score: result.score,
      duration: result.duration,
      steps: result.totalSteps,
      date: result.finishedAt,
    );
  }

  final String adventureTitle;

  /// Code secret retrouvé avec les lettres (ex. « SUFETULA »).
  final String code;
  final int score;
  final Duration duration;

  /// Nombre d'étapes de l'aventure, toutes réussies.
  final int steps;
  final DateTime date;

  /// Numéro du certificat, calculé avec la date et l'heure de la victoire :
  /// le 10 décembre 2026 à 9 h 30 → « KZ-20261210-0930 ».
  String get number {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'KZ-${date.year}${two(date.month)}${two(date.day)}'
        '-${two(date.hour)}${two(date.minute)}';
  }

  @override
  List<Object?> get props => [
    adventureTitle,
    code,
    score,
    duration,
    steps,
    date,
  ];
}
