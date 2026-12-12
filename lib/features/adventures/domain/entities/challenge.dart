import 'package:equatable/equatable.dart';

import '../../../../core/utils/text_normalizer.dart';
import 'step_type.dart';

/// Le défi à réussir une fois arrivé sur le lieu d'une étape.
///
/// `sealed` : il existe exactement une sous-classe par [StepType].
/// Chaque sous-classe ne contient que les champs utiles à son défi,
/// déjà typés (pas de `Map` à fouiller dans les widgets).
/// Un `switch` sur un [Challenge] doit traiter les 14 cas : le compilateur
/// le vérifie.
sealed class Challenge extends Equatable {
  const Challenge();

  /// Le type de défi, pour les libellés et les icônes.
  StepType get type;
}

/// L'arrivée à moins de 30 m suffit.
final class GpsChallenge extends Challenge {
  const GpsChallenge();

  @override
  StepType get type => StepType.gps;

  @override
  List<Object?> get props => const [];
}

/// Scanner le QR code posé sur le lieu.
final class QrChallenge extends Challenge {
  const QrChallenge({required this.qrCode});

  /// Texte attendu dans le QR code.
  final String qrCode;

  /// Le texte scanné doit être exactement [qrCode] (espaces autour ignorés).
  bool accepts(String scanned) => scanned.trim() == qrCode.trim();

  /// Code tapé à la main (écrit sous le QR code) : majuscules ignorées.
  bool acceptsTyped(String typed) =>
      typed.trim().toUpperCase() == qrCode.trim().toUpperCase();

  @override
  StepType get type => StepType.qr;

  @override
  List<Object?> get props => [qrCode];
}

/// Garder le téléphone orienté vers un cap pendant quelques secondes.
final class CompassChallenge extends Challenge {
  const CompassChallenge({
    required this.instruction,
    required this.targetHeading,
    required this.tolerance,
    required this.holdSeconds,
  });

  final String instruction;

  /// Cap visé, en degrés (0 = nord).
  final double targetHeading;

  /// Écart accepté autour du cap, en degrés.
  final double tolerance;

  final int holdSeconds;

  @override
  StepType get type => StepType.compass;

  @override
  List<Object?> get props => [
    instruction,
    targetHeading,
    tolerance,
    holdSeconds,
  ];
}

/// Prendre une photo (enregistrée comme souvenir).
final class PhotoChallenge extends Challenge {
  const PhotoChallenge({required this.instruction});

  final String instruction;

  @override
  StepType get type => StepType.photo;

  @override
  List<Object?> get props => [instruction];
}

/// Remettre les pièces d'une image à leur place.
final class PuzzleChallenge extends Challenge {
  const PuzzleChallenge({required this.image, required this.grid});

  /// Chemin de l'image, relatif au dossier `assets/`.
  final String image;

  /// Nombre de pièces par côté (3 → 9 pièces).
  final int grid;

  @override
  StepType get type => StepType.puzzle;

  @override
  List<Object?> get props => [image, grid];
}

/// Retrouver le mot caché sous des lettres mélangées.
final class AnagramChallenge extends Challenge {
  const AnagramChallenge({required this.scrambled, required this.answers});

  final String scrambled;
  final List<String> answers;

  /// Le mot tapé est accepté sans tenir compte des accents ni des majuscules.
  bool accepts(String input) => TextNormalizer.matchesAny(input, answers);

  @override
  StepType get type => StepType.anagram;

  @override
  List<Object?> get props => [scrambled, answers];
}

/// Toucher la bonne réponse parmi plusieurs choix.
final class QuizChallenge extends Challenge {
  const QuizChallenge({required this.choices, required this.answerIndex});

  final List<String> choices;

  /// Position de la bonne réponse dans [choices] (commence à 0).
  final int answerIndex;

  bool accepts(int choiceIndex) => choiceIndex == answerIndex;

  @override
  StepType get type => StepType.quiz;

  @override
  List<Object?> get props => [choices, answerIndex];
}

/// Dire la réponse à voix haute.
final class VoiceChallenge extends Challenge {
  const VoiceChallenge({required this.answers, required this.locale});

  final List<String> answers;

  /// Langue de la reconnaissance vocale, par exemple `fr_FR`.
  final String locale;

  /// La phrase reconnue doit **contenir** une des réponses
  /// (« je crois que c'est le forum » contient « forum »).
  bool accepts(String recognized) {
    final heard = ' ${TextNormalizer.normalize(recognized)} ';
    return answers.any((answer) {
      final word = TextNormalizer.normalize(answer);
      return word.isNotEmpty && heard.contains(' $word ');
    });
  }

  @override
  StepType get type => StepType.voice;

  @override
  List<Object?> get props => [answers, locale];
}

/// Toucher la bonne zone d'une image.
final class ImageTapChallenge extends Challenge {
  const ImageTapChallenge({
    required this.image,
    required this.targetX,
    required this.targetY,
    required this.radius,
  });

  final String image;

  /// Centre de la cible et rayon, en valeurs relatives (de 0 à 1).
  final double targetX;
  final double targetY;
  final double radius;

  @override
  StepType get type => StepType.imageTap;

  @override
  List<Object?> get props => [image, targetX, targetY, radius];
}

/// Remettre une liste mélangée dans le bon ordre.
final class OrderChallenge extends Challenge {
  const OrderChallenge({required this.items});

  /// Les éléments, déjà dans le bon ordre.
  final List<String> items;

  @override
  StepType get type => StepType.order;

  @override
  List<Object?> get props => [items];
}

/// Taper la réponse au clavier.
final class TextChallenge extends Challenge {
  const TextChallenge({required this.answers});

  final List<String> answers;

  bool accepts(String input) => TextNormalizer.matchesAny(input, answers);

  @override
  StepType get type => StepType.text;

  @override
  List<Object?> get props => [answers];
}

/// Faire du bruit assez fort et assez longtemps.
final class SoundChallenge extends Challenge {
  const SoundChallenge({required this.minSeconds, required this.minDecibels});

  /// Règle 6 : un enregistrement dure **au moins 10 secondes**, même si
  /// le JSON demande moins.
  static const int minimumSeconds = 10;

  final int minSeconds;
  final double minDecibels;

  /// Durée à atteindre : la plus grande entre le JSON et la règle 6.
  Duration get requiredDuration => Duration(
    seconds: minSeconds > minimumSeconds ? minSeconds : minimumSeconds,
  );

  /// Avancement de l'enregistrement, de 0 à 1 (pour la barre de progression).
  double progress(Duration recorded) =>
      (recorded.inMilliseconds / requiredDuration.inMilliseconds).clamp(0, 1);

  /// Réussi si l'enregistrement a duré assez longtemps **et** si le son
  /// le plus fort a atteint [minDecibels].
  bool accepts({required Duration recorded, required double peakDecibels}) =>
      recorded >= requiredDuration && peakDecibels >= minDecibels;

  @override
  StepType get type => StepType.sound;

  @override
  List<Object?> get props => [minSeconds, minDecibels];
}

/// Dire si une affirmation est vraie ou fausse.
final class TrueFalseChallenge extends Challenge {
  const TrueFalseChallenge({required this.statement, required this.answer});

  final String statement;
  final bool answer;

  bool accepts(bool choice) => choice == answer;

  @override
  StepType get type => StepType.trueFalse;

  @override
  List<Object?> get props => [statement, answer];
}

/// Taper le code secret.
final class CodeChallenge extends Challenge {
  const CodeChallenge({required this.answers});

  final List<String> answers;

  bool accepts(String input) => TextNormalizer.matchesAny(input, answers);

  /// Nombre de caractères du code, pour guider la saisie (« 8 lettres »).
  int get length => answers.isEmpty ? 0 : answers.first.length;

  @override
  StepType get type => StepType.code;

  @override
  List<Object?> get props => [answers];
}
