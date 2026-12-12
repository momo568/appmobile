import 'package:kenz/features/game/domain/game_result.dart';
import 'package:kenz/features/profile/domain/result_repository.dart';

/// Fausse version de [ResultRepository] pour les tests :
/// les parties sont gardées en mémoire, sans Hive.
class InMemoryResultRepository implements ResultRepository {
  InMemoryResultRepository([List<GameResult> initial = const []]) {
    for (final result in initial) {
      saved['${result.adventureId}_${result.finishedAt}'] = result;
    }
  }

  /// Parties enregistrées (lisibles par les tests), sans doublon.
  final Map<String, GameResult> saved = {};

  @override
  Future<List<GameResult>> getAll() async =>
      saved.values.toList()
        ..sort((a, b) => b.finishedAt.compareTo(a.finishedAt));

  @override
  Future<void> save(GameResult result) async {
    saved['${result.adventureId}_${result.finishedAt}'] = result;
  }
}
