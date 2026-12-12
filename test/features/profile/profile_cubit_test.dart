import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/game/domain/game_result.dart';
import 'package:kenz/features/profile/domain/profile_stats.dart';
import 'package:kenz/features/profile/domain/result_repository.dart';
import 'package:kenz/features/profile/presentation/profile_cubit.dart';
import 'package:kenz/features/profile/presentation/profile_state.dart';

import '../../helpers/in_memory_result_repository.dart';
import '../../helpers/profile_fixtures.dart';

/// Stockage du téléphone en panne.
class BrokenResultRepository implements ResultRepository {
  @override
  Future<List<GameResult>> getAll() =>
      throw const CacheFailure('Impossible de lire ton historique.');

  @override
  Future<void> save(GameResult result) =>
      throw const CacheFailure("Impossible d'enregistrer cette partie.");
}

void main() {
  blocTest<ProfileCubit, ProfileState>(
    'aucune partie → ProfileEmpty',
    build: () => ProfileCubit(InMemoryResultRepository()),
    act: (cubit) => cubit.load(),
    expect: () => [const ProfileEmpty()],
  );

  blocTest<ProfileCubit, ProfileState>(
    'des parties → ProfileLoaded avec les statistiques',
    build: () => ProfileCubit(InMemoryResultRepository([result()])),
    act: (cubit) => cubit.load(),
    expect: () => [
      ProfileLoaded(ProfileStats.fromResults([result()])),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'record : la partie est enregistrée et le profil recalculé',
    build: () => ProfileCubit(InMemoryResultRepository()),
    act: (cubit) => cubit.record(result()),
    expect: () => [
      ProfileLoaded(ProfileStats.fromResults([result()])),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'stockage en panne → ProfileError avec un message clair',
    build: () => ProfileCubit(BrokenResultRepository()),
    act: (cubit) => cubit.load(),
    expect: () => [const ProfileError('Impossible de lire ton historique.')],
  );
}
