import 'package:equatable/equatable.dart';

import '../../../../core/utils/geo_utils.dart';
import 'adventure_step.dart';
import 'step_type.dart';

/// Niveau de difficulté d'une aventure.
enum Difficulty {
  easy('Facile'),
  medium('Moyen'),
  hard('Difficile');

  const Difficulty(this.label);

  final String label;
}

/// Une chasse au trésor sur un site archéologique.
///
/// Entité du domain : du Dart pur, sans JSON ni Flutter.
/// La lecture du JSON se fait dans la couche data (`AdventureModel`).
class Adventure extends Equatable {
  const Adventure({
    required this.id,
    required this.title,
    required this.city,
    required this.governorate,
    required this.difficulty,
    required this.durationMinutes,
    required this.wikiTitle,
    required this.location,
    required this.image,
    required this.description,
    required this.secretCode,
    required this.coordsVerified,
    required this.steps,
    this.imageCredit,
  });

  /// Identifiant utilisé dans l'adresse `/adventure/:id`.
  final String id;
  final String title;
  final String city;
  final String governorate;
  final Difficulty difficulty;
  final int durationMinutes;

  /// Titre de la page Wikipédia du site (pour le résumé).
  final String wikiTitle;

  /// Position du site (pour la météo).
  final LatLon location;

  /// Chemin de l'image de couverture, relatif au dossier `assets/`.
  final String image;

  /// Auteur et licence de la photo de couverture (ex. « Skander Zarrad · CC BY-SA 4.0 »).
  final String? imageCredit;
  final String description;

  /// Code formé par les lettres gagnées : le code du trésor.
  final String secretCode;

  /// `false` tant que les coordonnées n'ont pas été vérifiées sur place.
  final bool coordsVerified;

  /// Étapes triées par [AdventureStep.order].
  final List<AdventureStep> steps;

  int get stepCount => steps.length;

  /// Nombre de lettres du code à gagner pendant l'aventure.
  int get letterCount => steps.where((step) => step.letter != null).length;

  /// Nombre de photos de lieux à débloquer (une par étape qui en a une).
  int get photoCount => steps.where((step) => step.photo != null).length;

  /// Positions des étapes, dans l'ordre (pour la carte du parcours).
  List<LatLon> get stepLocations => [for (final step in steps) step.location];

  /// Types de défis de l'aventure, sans doublon, dans l'ordre d'apparition.
  /// Un `Set` littéral garde l'ordre d'insertion.
  List<StepType> get challengeTypes =>
      {for (final step in steps) step.type}.toList();

  /// « Sbeitla · Kasserine », ou « Sfax » si la ville et le gouvernorat ont
  /// le même nom.
  String get place => city == governorate ? city : '$city · $governorate';

  @override
  List<Object?> get props => [
    id,
    title,
    city,
    governorate,
    difficulty,
    durationMinutes,
    wikiTitle,
    location,
    image,
    imageCredit,
    description,
    secretCode,
    coordsVerified,
    steps,
  ];
}
