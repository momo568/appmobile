import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../game/domain/progress_repository.dart';
import '../domain/solved_steps_reader.dart';
import 'solved_steps_state.dart';

/// Les étapes réussies à afficher sur la carte des souvenirs, et la ville
/// sur laquelle elle est centrée.
///
/// Si la lecture échoue, la carte garde ses souvenirs, sans les étapes.
class SolvedStepsCubit extends Cubit<SolvedStepsState> {
  SolvedStepsCubit(this._reader) : super(const SolvedStepsState());

  final SolvedStepsReader _reader;

  /// La partie déjà prise en compte : si elle change, le joueur a joué
  /// depuis sa dernière visite.
  LastPlayed? _lastPlayed;

  /// Relit les étapes, à chaque retour sur la carte.
  ///
  /// Le joueur vient de jouer à Sbeitla ? La carte passe à Sbeitla.
  /// Sinon, elle garde la ville qu'il a choisie.
  Future<void> load() async {
    try {
      final adventures = await _reader.read();
      if (isClosed) return;
      final last = _reader.lastPlayed;
      final wanted = last == _lastPlayed
          ? state.selectedId
          : last?.adventureId;
      _lastPlayed = last;
      // Aventure retirée du JSON : on montre tout.
      final exists = adventures.any((adventure) => adventure.id == wanted);
      emit(
        SolvedStepsState(
          adventures: adventures,
          selectedId: exists ? wanted : null,
        ),
      );
    } on Failure {
      // Aventures ou historique illisibles : on n'affiche pas d'étape.
      _lastPlayed = null;
      if (!isClosed) emit(const SolvedStepsState());
    }
  }

  /// Une pastille touchée. [adventureId] `null` = toutes les aventures.
  void select(String? adventureId) => emit(
    SolvedStepsState(adventures: state.adventures, selectedId: adventureId),
  );
}
