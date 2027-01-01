import '../../adventures/domain/entities/adventure.dart';
import '../../adventures/domain/repositories/adventure_repository.dart';
import '../../game/domain/game_result.dart';
import '../../game/domain/progress_repository.dart';
import '../../profile/domain/result_repository.dart';
import 'adventure_on_map.dart';
import 'solved_step.dart';

/// Rassemble les étapes réussies, aventure par aventure :
/// - aventure en cours : les étapes de la progression sauvegardée ;
/// - aventure terminée : ses N premières étapes (elles se font dans
///   l'ordre, règle 2), N étant le nombre d'étapes réussies.
class SolvedStepsReader {
  const SolvedStepsReader({
    required this.adventures,
    required this.progress,
    required this.results,
  });

  final AdventureRepository adventures;
  final ProgressRepository progress;
  final ResultRepository results;

  /// Dernière aventure jouée : la carte s'ouvre sur elle.
  LastPlayed? get lastPlayed => progress.lastPlayed;

  /// Les aventures à montrer : celles qui ont une étape réussie, et la
  /// dernière jouée même si aucune étape n'est encore réussie.
  Future<List<AdventureOnMap>> read() async {
    final catalog = await adventures.getAdventures();
    final finished = await results.getAll();
    final lastId = lastPlayed?.adventureId;

    return [
      for (final adventure in catalog.adventures)
        if (_solvedSteps(adventure, finished) case final steps
            when steps.isNotEmpty || adventure.id == lastId)
          AdventureOnMap(
            id: adventure.id,
            city: adventure.city,
            location: adventure.location,
            steps: steps,
          ),
    ];
  }

  /// Les étapes réussies d'une aventure, dans l'ordre du parcours.
  List<SolvedStep> _solvedSteps(
    Adventure adventure,
    List<GameResult> finished,
  ) {
    final steps = [...adventure.steps]
      ..sort((a, b) => a.order.compareTo(b.order));

    // Numéros (`order`) des étapes réussies.
    final solved = <int>{...?progress.load(adventure.id)?.solvedSteps};
    for (final result in finished) {
      if (result.adventureId != adventure.id) continue;
      solved.addAll(steps.take(result.solvedSteps).map((step) => step.order));
    }

    return [
      for (final step in steps)
        if (solved.contains(step.order))
          SolvedStep(
            adventureId: adventure.id,
            adventureTitle: adventure.title,
            order: step.order,
            name: step.name,
            position: step.location,
          ),
    ];
  }
}
