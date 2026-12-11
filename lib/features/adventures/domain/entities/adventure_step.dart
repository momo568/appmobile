import 'package:equatable/equatable.dart';

import '../../../../core/utils/geo_utils.dart';
import '../../../../core/utils/text_normalizer.dart';
import 'challenge.dart';
import 'step_type.dart';

/// Une étape d'une aventure : un lieu à trouver, puis un défi à réussir.
///
/// Nommée `AdventureStep` (et pas `Step`) : Flutter a déjà une classe `Step`
/// (pour le widget `Stepper`), les deux noms se mélangeraient dans les écrans.
class AdventureStep extends Equatable {
  const AdventureStep({
    required this.order,
    required this.name,
    required this.location,
    required this.riddle,
    required this.hints,
    required this.challenge,
    this.letter,
    this.fallbackQuestion,
    this.photo,
    this.photoCredit,
  });

  /// Numéro de l'étape (1, 2, 3…) : les étapes se font dans cet ordre.
  final int order;

  /// Nom du lieu. C'est la réponse de l'énigme : à ne pas afficher avant.
  final String name;

  final LatLon location;

  /// Énigme qui fait deviner le lieu.
  final String riddle;

  /// Indices, du plus vague au plus précis (3 au maximum sont utilisés).
  final List<String> hints;

  /// Le défi qui valide l'étape.
  final Challenge challenge;

  /// Lettre du code secret gagnée à cette étape (pas sur toutes les étapes).
  final String? letter;

  /// Question de secours si le lieu est fermé ou inaccessible.
  final FallbackQuestion? fallbackQuestion;

  /// Photo du lieu (chemin relatif à `assets/`), montrée en récompense
  /// une fois l'étape réussie : l'afficher avant donnerait la réponse.
  final String? photo;

  /// Auteur et licence de [photo].
  final String? photoCredit;

  /// Raccourci vers le type du défi.
  StepType get type => challenge.type;

  @override
  List<Object?> get props => [
    order,
    name,
    location,
    riddle,
    hints,
    challenge,
    letter,
    fallbackQuestion,
    photo,
    photoCredit,
  ];
}

/// Question qui remplace la validation GPS ou QR quand le lieu est fermé.
final class FallbackQuestion extends Equatable {
  const FallbackQuestion({required this.question, required this.answers});

  final String question;

  /// Réponses acceptées (comparées après normalisation du texte).
  final List<String> answers;

  bool accepts(String input) => TextNormalizer.matchesAny(input, answers);

  @override
  List<Object?> get props => [question, answers];
}
