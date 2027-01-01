import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../core/utils/geo_utils.dart';
import '../../memories/domain/memory_locator.dart';
import '../domain/nearby_sites_repository.dart';
import 'nearby_state.dart';

/// ViewModel de l'écran « Sites à proximité » : position du joueur,
/// puis géorecherche Wikipédia autour de lui.
class NearbyCubit extends Cubit<NearbyState> {
  NearbyCubit(this._repository, this._locator) : super(const NearbySearching());

  final NearbySitesRepository _repository;

  /// Trouve la position (permission demandée à ce moment-là).
  final MemoryLocator _locator;

  Future<void> search() async {
    emit(const NearbySearching());
    final located = await _locator.locate();
    // switch exhaustif sur la sealed class LocateResult.
    switch (located) {
      case PositionNotFound(:final message):
        if (!isClosed) emit(NearbyError(message));
      case PositionFound(:final position):
        await _loadAround(position);
    }
  }

  /// Cherche autour de [center], sans demander la position du joueur
  /// (bouton « Voir les sites de Sbeitla »).
  Future<void> searchAround(LatLon center) async {
    emit(const NearbySearching());
    await _loadAround(center);
  }

  Future<void> _loadAround(LatLon center) async {
    try {
      final sites = await _repository.around(center);
      if (isClosed) return;
      emit(sites.isEmpty ? const NearbyEmpty() : NearbyLoaded(sites));
    } on Failure catch (failure) {
      if (!isClosed) emit(NearbyError(failure.message));
    }
  }
}
