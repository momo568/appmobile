import 'memory.dart';

/// Accès aux souvenirs, stockés sur le téléphone.
///
/// Les méthodes lèvent une `CacheFailure` si le stockage ne répond pas.
abstract interface class MemoryRepository {
  /// Tous les souvenirs, du plus récent au plus ancien.
  Future<List<Memory>> getAll();

  /// Le souvenir [id], ou `null` s'il n'existe pas (ou plus).
  Future<Memory?> getById(String id);

  /// Crée le souvenir à partir du brouillon et le renvoie.
  /// Le brouillon doit respecter la règle 11 ([MemoryDraft.isValid]).
  Future<Memory> add(MemoryDraft draft);

  /// Supprime le souvenir et ses fichiers (photo, audio).
  Future<void> delete(String id);
}
