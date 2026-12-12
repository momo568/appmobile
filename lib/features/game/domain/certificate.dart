import 'package:equatable/equatable.dart';

import '../../../core/utils/french_format.dart';
import 'game_result.dart';

/// Certificat d'explorateur, remis à la fin d'une aventure.
///
/// Règle 10 : il n'est délivré que si **toutes** les étapes sont validées.
/// On le crée donc avec [Certificate.fromResult], qui renvoie `null` sinon.
final class Certificate extends Equatable {
  const Certificate({
    required this.adventureTitle,
    required this.code,
    required this.score,
    required this.duration,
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
      date: result.finishedAt,
    );
  }

  final String adventureTitle;

  /// Code secret retrouvé avec les lettres (ex. « SUFETULA »).
  final String code;
  final int score;
  final Duration duration;
  final DateTime date;

  /// Sous-titre de la carte : « Le secret de Sufetula · 10 déc. 2026 ».
  String get subtitle => '$adventureTitle · ${FrenchFormat.date(date)}';

  /// Texte envoyé quand le joueur partage son certificat.
  String get shareText =>
      '🏆 Certificat d\'explorateur Kenz\n'
      'J\'ai trouvé le trésor de « $adventureTitle » !\n'
      'Code secret : $code\n'
      'Score : ${FrenchFormat.number(score)} points · '
      'Temps : ${FrenchFormat.duration(duration)}\n'
      'Le ${FrenchFormat.date(date)}';

  @override
  List<Object?> get props => [adventureTitle, code, score, duration, date];
}
