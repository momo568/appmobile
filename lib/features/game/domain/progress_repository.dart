import 'progress.dart';

/// La dernière sauvegarde : quelle aventure, et quand.
typedef LastPlayed = ({String adventureId, DateTime at});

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

  /// Dernière aventure jouée, même si elle est terminée (`null` : aucune).
  /// La carte des souvenirs s'ouvre sur sa ville.
  LastPlayed? get lastPlayed;
}
