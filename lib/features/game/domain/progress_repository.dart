import 'progress.dart';

/// Contrat de stockage de la progression (une par aventure).
///
/// Le GameCubit ne connaît que ce contrat, pas Hive : dans les tests,
/// on le remplace par une version gardée en mémoire.
abstract interface class ProgressRepository {
  /// Progression sauvegardée pour [adventureId], ou `null` si l'aventure
  /// n'a pas été commencée.
  Progress? load(String adventureId);

  /// Sauvegarde la progression sur le téléphone.
  Future<void> save(Progress progress);

  /// Efface la progression (aventure terminée).
  Future<void> clear(String adventureId);
}
