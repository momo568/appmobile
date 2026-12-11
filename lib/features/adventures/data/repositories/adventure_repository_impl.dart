import '../../../../core/error/failures.dart';
import '../../domain/entities/adventure.dart';
import '../../domain/entities/adventure_catalog.dart';
import '../../domain/repositories/adventure_repository.dart';
import '../datasources/adventure_local_data_source.dart';
import '../datasources/adventure_remote_data_source.dart';

/// Récupère les aventures : d'abord sur notre API, sinon dans la copie locale.
class AdventureRepositoryImpl implements AdventureRepository {
  AdventureRepositoryImpl(this._remote, this._local);

  final AdventureRemoteDataSource _remote;
  final AdventureLocalDataSource _local;

  /// Dernières aventures chargées, gardées en mémoire : l'écran de détail
  /// les retrouve tout de suite, sans refaire d'appel réseau.
  AdventureCatalog? _cache;

  @override
  Future<AdventureCatalog> getAdventures({bool forceRefresh = false}) async {
    final cached = _cache;
    if (cached != null && !forceRefresh) return cached;

    // 1. Notre API sur GitHub Pages.
    try {
      final adventures = await _remote.fetchAdventures();
      return _cache = AdventureCatalog(
        adventures: adventures,
        isOffline: false,
      );
    } on Exception {
      // Pas de réseau, délai dépassé ou JSON invalide : on passe au plan B.
    }

    // 2. La copie locale livrée avec l'application.
    try {
      final adventures = await _local.loadAdventures();
      return _cache = AdventureCatalog(adventures: adventures, isOffline: true);
    } on Exception {
      throw const CacheFailure('Impossible de charger les aventures.');
    }
  }

  @override
  Future<Adventure?> getAdventureById(String id) async {
    final catalog = await getAdventures();
    for (final adventure in catalog.adventures) {
      if (adventure.id == id) return adventure;
    }
    return null;
  }
}
