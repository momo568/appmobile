import 'package:hive/hive.dart';

import '../domain/progress.dart';
import '../domain/progress_repository.dart';
import 'progress_model.dart';

/// Progression des aventures dans une boîte Hive.
///
/// Une entrée par aventure, rangée sous son identifiant (ex. `sbeitla`).
/// Pas de génération de code Hive : on range une `Map` simple.
class HiveProgressRepository implements ProgressRepository {
  HiveProgressRepository(this._box);

  /// Nom de la boîte Hive, ouverte dans `main.dart`.
  static const String boxName = 'progress';

  final Box<dynamic> _box;

  @override
  Progress? load(String adventureId) {
    final saved = _box.get(adventureId);
    if (saved is! Map) return null;
    // Une sauvegarde abîmée ne doit pas bloquer le jeu : on recommence.
    try {
      return ProgressModel.fromJson(Map<String, dynamic>.from(saved));
    } on Object {
      return null;
    }
  }

  @override
  Future<void> save(Progress progress) {
    return _box.put(
      progress.adventureId,
      ProgressModel.fromEntity(progress).toJson(),
    );
  }

  @override
  Future<void> clear(String adventureId) => _box.delete(adventureId);
}
