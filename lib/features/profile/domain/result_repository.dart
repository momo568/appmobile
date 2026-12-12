import '../../game/domain/game_result.dart';

/// Historique des parties terminées (pour le profil).
///
/// Interface du domain : la version Hive est dans la couche data,
/// une version en mémoire sert dans les tests.
abstract interface class ResultRepository {
  /// Toutes les parties terminées, de la plus récente à la plus ancienne.
  Future<List<GameResult>> getAll();

  /// Enregistre une partie terminée. Enregistrer deux fois la même
  /// partie (même aventure, même heure de fin) ne crée pas de doublon.
  Future<void> save(GameResult result);
}
