import '../../domain/entities/adventure_step.dart';
import 'challenge_model.dart';
import 'json_reader.dart';

/// Une étape lue depuis le JSON.
///
/// Elle hérite de l'entité [AdventureStep] : le reste de l'application
/// la manipule comme une étape normale.
class AdventureStepModel extends AdventureStep {
  const AdventureStepModel({
    required super.order,
    required super.name,
    required super.location,
    required super.riddle,
    required super.hints,
    required super.challenge,
    super.letter,
    super.fallbackQuestion,
    super.photo,
    super.photoCredit,
  });

  factory AdventureStepModel.fromJson(Map<String, dynamic> json) {
    final fallback = json.readOptional<Map<String, dynamic>>(
      'fallbackQuestion',
    );
    return AdventureStepModel(
      order: json.read<int>('order'),
      name: json.read<String>('name'),
      location: (lat: json.readDouble('lat'), lon: json.readDouble('lon')),
      riddle: json.read<String>('riddle'),
      hints: json.readStringList('hints'),
      challenge: ChallengeModel.fromJson(json),
      letter: json.readOptional<String>('letter'),
      photo: json.readOptional<String>('photo'),
      photoCredit: json.readOptional<String>('photoCredit'),
      fallbackQuestion: fallback == null
          ? null
          : FallbackQuestion(
              question: fallback.read<String>('question'),
              answers: fallback.readStringList('answers'),
            ),
    );
  }
}
