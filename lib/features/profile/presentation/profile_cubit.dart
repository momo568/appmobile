import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../game/domain/game_result.dart';
import '../domain/profile_stats.dart';
import '../domain/result_repository.dart';
import 'profile_state.dart';

/// ViewModel (MVVM) du profil.
///
/// Il vit au-dessus des écrans (dans `KenzApp`) : une partie terminée
/// apparaît tout de suite dans l'onglet Profil.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileLoading());

  final ResultRepository _repository;

  Future<void> load() async {
    try {
      final results = await _repository.getAll();
      emit(
        results.isEmpty
            ? const ProfileEmpty()
            : ProfileLoaded(ProfileStats.fromResults(results)),
      );
    } on Failure catch (failure) {
      emit(ProfileError(failure.message));
    }
  }

  /// Enregistre une partie terminée (appelé à l'ouverture du trésor),
  /// puis recalcule le profil.
  Future<void> record(GameResult result) async {
    try {
      await _repository.save(result);
    } on Failure catch (failure) {
      emit(ProfileError(failure.message));
      return;
    }
    await load();
  }
}
