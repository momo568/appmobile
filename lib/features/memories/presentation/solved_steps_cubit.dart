import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../domain/solved_step.dart';
import '../domain/solved_steps_reader.dart';

/// Les étapes réussies à afficher sur la carte des souvenirs.
///
/// L'état est simplement la liste (vide au départ). Si la lecture
/// échoue, la carte garde ses souvenirs, sans les étapes.
class SolvedStepsCubit extends Cubit<List<SolvedStep>> {
  SolvedStepsCubit(this._reader) : super(const []);

  final SolvedStepsReader _reader;

  Future<void> load() async {
    try {
      final steps = await _reader.read();
      if (!isClosed) emit(steps);
    } on Failure {
      // Aventures ou historique illisibles : on n'affiche pas d'étape.
      if (!isClosed) emit(const []);
    }
  }
}
