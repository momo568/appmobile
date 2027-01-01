import 'package:hive/hive.dart';

import '../domain/progress.dart';
import '../domain/progress_repository.dart';
import 'progress_model.dart';

/// Progression des aventures dans une boîte Hive.
///
/// Une entrée par aventure, rangée sous son identifiant (ex. `sbeitla`).
/// Pas de génération de code Hive : on range une `Map` simple.
class HiveProgressRepository implements ProgressRepository {
  HiveProgressRepository(this._box, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// Nom de la boîte Hive, ouverte dans `main.dart`.
  static const String boxName = 'progress';

  /// Entrée à part : les autres clés sont des identifiants d'aventure.
  static const String _lastPlayedKey = '#lastPlayed';

  final Box<dynamic> _box;

  /// Horloge injectable : les tests choisissent l'heure.
  final DateTime Function() _now;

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
    return _box.putAll({
      progress.adventureId: ProgressModel.fromEntity(progress).toJson(),
      _lastPlayedKey: {
        'id': progress.adventureId,
        'at': _now().millisecondsSinceEpoch,
      },
    });
  }

  @override
  Future<void> clear(String adventureId) => _box.delete(adventureId);

  @override
  LastPlayed? get lastPlayed {
    final Object? saved = _box.get(_lastPlayedKey);
    if (saved case {'id': final String id, 'at': final int at}) {
      return (adventureId: id, at: DateTime.fromMillisecondsSinceEpoch(at));
    }
    return null;
  }
}
