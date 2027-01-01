import 'package:kenz/features/game/domain/progress.dart';
import 'package:kenz/features/game/domain/progress_repository.dart';

/// Fausse version de [ProgressRepository] pour les tests :
/// les progressions sont gardées en mémoire, sans Hive ni fichier.
class InMemoryProgressRepository implements ProgressRepository {
  InMemoryProgressRepository([Progress? initial]) {
    if (initial != null) _store(initial);
  }

  /// Progressions sauvegardées (lisibles par les tests).
  final Map<String, Progress> saved = {};

  @override
  LastPlayed? lastPlayed;

  /// Chaque sauvegarde avance l'heure d'une seconde.
  int _saves = 0;

  void _store(Progress progress) {
    saved[progress.adventureId] = progress;
    _saves++;
    lastPlayed = (
      adventureId: progress.adventureId,
      at: DateTime(2027).add(Duration(seconds: _saves)),
    );
  }

  @override
  Progress? load(String adventureId) => saved[adventureId];

  @override
  Future<void> save(Progress progress) async => _store(progress);

  @override
  Future<void> clear(String adventureId) async {
    saved.remove(adventureId);
  }
}
