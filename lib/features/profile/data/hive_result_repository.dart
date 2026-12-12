import 'package:hive/hive.dart';

import '../../../core/error/failures.dart';
import '../../game/domain/game_result.dart';
import '../domain/result_repository.dart';
import 'game_result_model.dart';

/// Historique des parties dans une boîte Hive.
///
/// Chaque partie est rangée sous une clé « aventure + heure de fin » :
/// enregistrer deux fois la même partie la remplace, sans doublon.
class HiveResultRepository implements ResultRepository {
  HiveResultRepository(this._box);

  /// Nom de la boîte Hive, ouverte dans `main.dart`.
  static const String boxName = 'results';

  final Box<dynamic> _box;

  /// Clé unique d'une partie.
  static String keyOf(GameResult result) =>
      '${result.adventureId}_${result.finishedAt.microsecondsSinceEpoch}';

  @override
  Future<List<GameResult>> getAll() async {
    try {
      // Une entrée abîmée est ignorée : les autres parties s'affichent.
      final results = _box.values.map(_read).nonNulls.toList()
        ..sort((a, b) => b.finishedAt.compareTo(a.finishedAt));
      return results;
    } on Object {
      throw const CacheFailure('Impossible de lire ton historique.');
    }
  }

  @override
  Future<void> save(GameResult result) async {
    try {
      await _box.put(keyOf(result), GameResultModel.toJson(result));
    } on Object {
      throw const CacheFailure("Impossible d'enregistrer cette partie.");
    }
  }

  /// `null` si l'entrée est absente ou abîmée.
  GameResult? _read(Object? entry) {
    if (entry is! Map) return null;
    try {
      return GameResultModel.fromJson(entry);
    } on Object {
      return null;
    }
  }
}
