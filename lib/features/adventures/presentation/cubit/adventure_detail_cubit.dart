import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/adventure_repository.dart';
import 'adventure_detail_state.dart';

/// ViewModel de l'écran de détail : retrouve l'aventure par son id.
///
/// Le résumé Wikipédia et la météo ont leurs propres Cubits,
/// dans les cartes autonomes `WikipediaSummaryCard` et `WeatherAdviceCard`.
class AdventureDetailCubit extends Cubit<AdventureDetailState> {
  AdventureDetailCubit(this._repository)
    : super(const AdventureDetailLoading());

  final AdventureRepository _repository;

  Future<void> load(String id) async {
    emit(const AdventureDetailLoading());
    try {
      final adventure = await _repository.getAdventureById(id);
      // L'écran a été fermé pendant le chargement : on n'émet plus rien.
      if (isClosed) return;
      emit(
        adventure == null
            ? const AdventureDetailNotFound()
            : AdventureDetailLoaded(adventure),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(AdventureDetailError(failure.message));
    }
  }
}
