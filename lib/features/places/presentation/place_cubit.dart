import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../domain/place_repository.dart';
import 'place_state.dart';

/// ViewModel du résumé Wikipédia d'un lieu.
class PlaceCubit extends Cubit<PlaceState> {
  PlaceCubit(this._repository) : super(const PlaceLoading());

  final PlaceRepository _repository;

  Future<void> load(String wikiTitle) async {
    // Au départ l'état est déjà « chargement » ; utile pour « Réessayer ».
    if (state is! PlaceLoading) emit(const PlaceLoading());
    try {
      final place = await _repository.getPlace(wikiTitle);
      // L'écran a été fermé pendant le chargement : on n'émet plus rien.
      if (isClosed) return;
      emit(PlaceLoaded(place));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(PlaceError(failure.message));
    } catch (_) {
      if (isClosed) return;
      // Par exemple un JSON inattendu.
      emit(const PlaceError('Le résumé Wikipédia est illisible.'));
    }
  }
}
