import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/adventures/domain/entities/adventure.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_filter.dart';
import 'package:kenz/features/adventures/presentation/cubit/adventure_detail_cubit.dart';
import 'package:kenz/features/adventures/presentation/cubit/adventure_detail_state.dart';
import 'package:kenz/features/adventures/presentation/cubit/adventures_cubit.dart';
import 'package:kenz/features/adventures/presentation/cubit/adventures_state.dart';

import '../../helpers/adventure_fixtures.dart';

void main() {
  final sbeitla = buildAdventure();
  final bardo = buildAdventure(
    id: 'bardo',
    title: 'Les mosaïques du Bardo',
    city: 'Tunis',
    governorate: 'Tunis',
    difficulty: Difficulty.easy,
  );

  group('AdventuresCubit', () {
    test("démarre dans l'état AdventuresInitial", () {
      expect(
        AdventuresCubit(FakeAdventureRepository()).state,
        const AdventuresInitial(),
      );
    });

    blocTest<AdventuresCubit, AdventuresState>(
      'émet Loading puis Loaded',
      build: () => AdventuresCubit(FakeAdventureRepository()),
      act: (cubit) => cubit.load(),
      expect: () => [
        const AdventuresLoading(),
        AdventuresLoaded(adventures: [sbeitla], isOffline: false),
      ],
    );

    blocTest<AdventuresCubit, AdventuresState>(
      'indique les données hors connexion',
      build: () => AdventuresCubit(FakeAdventureRepository(isOffline: true)),
      act: (cubit) => cubit.load(),
      expect: () => [
        const AdventuresLoading(),
        AdventuresLoaded(adventures: [sbeitla], isOffline: true),
      ],
    );

    blocTest<AdventuresCubit, AdventuresState>(
      'émet Empty si le fichier ne contient aucune aventure',
      build: () => AdventuresCubit(FakeAdventureRepository(adventures: [])),
      act: (cubit) => cubit.load(),
      expect: () => [
        const AdventuresLoading(),
        const AdventuresEmpty(isOffline: false),
      ],
    );

    blocTest<AdventuresCubit, AdventuresState>(
      'émet Error avec le message de la Failure',
      build: () => AdventuresCubit(
        FakeAdventureRepository(failure: const CacheFailure('Oups')),
      ),
      act: (cubit) => cubit.load(),
      expect: () => [const AdventuresLoading(), const AdventuresError('Oups')],
    );

    blocTest<AdventuresCubit, AdventuresState>(
      'les filtres ne changent que les aventures visibles',
      build: () => AdventuresCubit(
        FakeAdventureRepository(adventures: [sbeitla, bardo]),
      ),
      act: (cubit) async {
        await cubit.load();
        cubit.selectDifficulty(Difficulty.easy);
      },
      skip: 2,
      verify: (cubit) {
        final state = cubit.state as AdventuresLoaded;
        expect(state.adventures, hasLength(2));
        expect(state.visibleAdventures, [bardo]);
        expect(state.cities, ['Sbeitla', 'Tunis']);
      },
    );

    blocTest<AdventuresCubit, AdventuresState>(
      'le rafraîchissement garde les filtres choisis',
      build: () => AdventuresCubit(FakeAdventureRepository()),
      seed: () => AdventuresLoaded(
        adventures: [sbeitla],
        isOffline: true,
        filter: const AdventureFilter(query: 'sufe'),
      ),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        AdventuresLoaded(
          adventures: [sbeitla],
          isOffline: false,
          filter: const AdventureFilter(query: 'sufe'),
        ),
      ],
    );
  });

  group('AdventureDetailCubit', () {
    blocTest<AdventureDetailCubit, AdventureDetailState>(
      "trouve l'aventure par son id",
      build: () => AdventureDetailCubit(FakeAdventureRepository()),
      act: (cubit) => cubit.load('sbeitla'),
      expect: () => [
        const AdventureDetailLoading(),
        AdventureDetailLoaded(sbeitla),
      ],
    );

    blocTest<AdventureDetailCubit, AdventureDetailState>(
      'émet NotFound pour un id inconnu',
      build: () => AdventureDetailCubit(FakeAdventureRepository()),
      act: (cubit) => cubit.load('atlantide'),
      expect: () => [
        const AdventureDetailLoading(),
        const AdventureDetailNotFound(),
      ],
    );
  });
}
