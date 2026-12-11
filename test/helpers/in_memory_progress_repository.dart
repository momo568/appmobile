import 'package:kenz/features/game/domain/progress.dart';
import 'package:kenz/features/game/domain/progress_repository.dart';

/// Fausse version de [ProgressRepository] pour les tests :
/// les progressions sont gardées en mémoire, sans Hive ni fichier.
class InMemoryProgressRepository implements ProgressRepository {
  InMemoryProgressRepository([Progress? initial]) {
    if (initial != null) saved[initial.adventureId] = initial;
  }

  /// Progressions sauvegardées (lisibles par les tests).
  final Map<String, Progress> saved = {};

  @override
  Progress? load(String adventureId) => saved[adventureId];

  @override
  Future<void> save(Progress progress) async {
    saved[progress.adventureId] = progress;
  }

  @override
  Future<void> clear(String adventureId) async {
    saved.remove(adventureId);
  }
}
