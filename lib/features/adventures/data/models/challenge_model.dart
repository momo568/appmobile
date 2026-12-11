import '../../domain/entities/challenge.dart';
import '../../domain/entities/step_type.dart';
import 'json_reader.dart';

/// Lecture du défi d'une étape, selon son champ `type`.
abstract final class ChallengeModel {
  /// Crée le bon [Challenge] à partir du JSON d'une étape.
  ///
  /// Le `switch` est exhaustif : si on ajoute un [StepType],
  /// le compilateur oblige à écrire sa lecture ici.
  static Challenge fromJson(Map<String, dynamic> json) {
    return switch (parseStepType(json.read<String>('type'))) {
      StepType.gps => const GpsChallenge(),
      StepType.qr => QrChallenge(qrCode: json.read<String>('qrCode')),
      StepType.compass => CompassChallenge(
        instruction: json.read<String>('instruction'),
        targetHeading: json.readDouble('targetHeading'),
        tolerance: json.readDouble('tolerance'),
        holdSeconds: json.read<int>('holdSeconds'),
      ),
      StepType.photo => PhotoChallenge(
        instruction: json.read<String>('instruction'),
      ),
      StepType.puzzle => PuzzleChallenge(
        image: json.read<String>('image'),
        grid: json.read<int>('grid'),
      ),
      StepType.anagram => AnagramChallenge(
        scrambled: json.read<String>('scrambled'),
        answers: json.readStringList('answers'),
      ),
      StepType.quiz => QuizChallenge(
        choices: json.readStringList('choices'),
        answerIndex: json.read<int>('answer'),
      ),
      StepType.voice => VoiceChallenge(
        answers: json.readStringList('answers'),
        locale: json.read<String>('locale'),
      ),
      StepType.imageTap => _imageTapFromJson(json),
      StepType.order => OrderChallenge(items: json.readStringList('items')),
      StepType.text => TextChallenge(answers: json.readStringList('answers')),
      StepType.sound => SoundChallenge(
        minSeconds: json.read<int>('minSeconds'),
        minDecibels: json.readDouble('minDecibels'),
      ),
      StepType.trueFalse => TrueFalseChallenge(
        statement: json.read<String>('statement'),
        answer: json.read<bool>('answer'),
      ),
      StepType.code => CodeChallenge(answers: json.readStringList('answers')),
    };
  }

  /// Le texte du JSON (`"imageTap"`) correspond au nom de la valeur de l'enum.
  static StepType parseStepType(String raw) {
    final type = StepType.values.asNameMap()[raw];
    if (type == null) {
      throw FormatException('Type de défi inconnu : « $raw ».');
    }
    return type;
  }

  static ImageTapChallenge _imageTapFromJson(Map<String, dynamic> json) {
    final target = json.readObject('target');
    return ImageTapChallenge(
      image: json.read<String>('image'),
      targetX: target.readDouble('x'),
      targetY: target.readDouble('y'),
      radius: target.readDouble('radius'),
    );
  }
}
