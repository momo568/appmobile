import '../entities/adventure.dart';
import '../entities/adventure_catalog.dart';

/// Contrat d'accès aux aventures, vu par la couche presentation.
///
/// Les Cubits ne connaissent que cette interface : dans les tests,
/// on la remplace par une fausse version sans réseau.
/// En cas d'échec, les méthodes lancent un `Failure` (`core/error`).
abstract interface class AdventureRepository {
  /// Charge toutes les aventures : depuis notre API (GitHub Pages),
  /// ou depuis la copie locale si le réseau échoue.
  ///
  /// [forceRefresh] ignore les aventures déjà chargées en mémoire.
  Future<AdventureCatalog> getAdventures({bool forceRefresh = false});

  /// L'aventure qui a cet [id], ou `null` si elle n'existe pas.
  Future<Adventure?> getAdventureById(String id);
}
