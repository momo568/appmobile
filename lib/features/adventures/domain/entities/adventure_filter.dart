import 'package:equatable/equatable.dart';

import '../../../../core/utils/text_normalizer.dart';
import 'adventure.dart';

/// Filtres de la liste des aventures : recherche, difficulté et ville.
///
/// Règle métier testée à part : elle ne dépend d'aucun widget.
final class AdventureFilter extends Equatable {
  const AdventureFilter({this.query = '', this.difficulty, this.city});

  /// Texte tapé dans la barre de recherche.
  final String query;

  /// `null` = toutes les difficultés.
  final Difficulty? difficulty;

  /// `null` = toutes les villes.
  final String? city;

  bool get isActive =>
      query.trim().isNotEmpty || difficulty != null || city != null;

  /// `true` si l'aventure passe tous les filtres.
  ///
  /// La recherche ignore les accents et les majuscules :
  /// « sbeitla » trouve « Sbeïtla ».
  bool matches(Adventure adventure) {
    if (difficulty != null && adventure.difficulty != difficulty) return false;
    if (city != null && adventure.city != city) return false;

    final search = TextNormalizer.normalize(query);
    if (search.isEmpty) return true;
    final searchable = TextNormalizer.normalize(
      '${adventure.title} ${adventure.city} ${adventure.governorate} '
      '${adventure.wikiTitle}',
    );
    return searchable.contains(search);
  }

  @override
  List<Object?> get props => [query, difficulty, city];
}
