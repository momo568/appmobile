import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/game/domain/progress.dart';
import 'package:kenz/features/memories/domain/solved_step.dart';
import 'package:kenz/features/memories/domain/solved_steps_reader.dart';
import 'package:kenz/features/memories/presentation/solved_steps_cubit.dart';

import '../../helpers/adventure_fixtures.dart';
import '../../helpers/in_memory_progress_repository.dart';
import '../../helpers/in_memory_result_repository.dart';
import '../../helpers/profile_fixtures.dart';

void main() {
  // L'aventure de test a 2 étapes : 1 « Musée », 2 « Forum ».
  final startedAt = DateTime(2026, 12, 12, 9);

  SolvedStepsReader reader({
    FakeAdventureRepository? adventures,
    InMemoryProgressRepository? progress,
    InMemoryResultRepository? results,
  }) => SolvedStepsReader(
    adventures: adventures ?? FakeAdventureRepository(),
    progress: progress ?? InMemoryProgressRepository(),
    results: results ?? InMemoryResultRepository(),
  );

  group('SolvedStepsReader', () {
    test('aucune partie → aucune étape', () async {
      expect(await reader().read(), isEmpty);
    });

    test('aventure en cours → les étapes de la progression', () async {
      // Arrange : l'étape 1 est réussie, l'étape 2 en cours.
      final progress = InMemoryProgressRepository(
        Progress.start(
          adventureId: 'sbeitla',
          startedAt: startedAt,
        ).solve(buildAdventure().steps.first),
      );

      // Act
      final steps = await reader(progress: progress).read();

      // Assert
      expect(steps, [
        const SolvedStep(
          adventureId: 'sbeitla',
          adventureTitle: 'Le secret de Sufetula',
          order: 1,
          name: 'Musée',
          position: (lat: 35.2400, lon: 9.1225),
        ),
      ]);
    });

    test('aventure terminée → ses N premières étapes', () async {
      // Arrange : partie terminée avec les 2 étapes réussies.
      final results = InMemoryResultRepository();
      await results.save(result(solvedSteps: 2, totalSteps: 2));

      // Act
      final steps = await reader(results: results).read();

      // Assert
      expect(steps.map((step) => step.name), ['Musée', 'Forum']);
    });

    test('une étape réussie deux fois n’apparaît qu’une fois', () async {
      // Arrange : une partie terminée + une nouvelle partie en cours.
      final results = InMemoryResultRepository();
      await results.save(result(solvedSteps: 2, totalSteps: 2));
      final progress = InMemoryProgressRepository(
        Progress.start(
          adventureId: 'sbeitla',
          startedAt: startedAt,
        ).solve(buildAdventure().steps.first),
      );

      // Act
      final steps = await reader(results: results, progress: progress).read();

      // Assert
      expect(steps, hasLength(2));
    });

    test('résultat d’une aventure retirée du JSON → ignoré', () async {
      final results = InMemoryResultRepository();
      await results.save(result(adventureId: 'carthage', solvedSteps: 3));

      expect(await reader(results: results).read(), isEmpty);
    });
  });

  group('SolvedStepsCubit', () {
    late InMemoryResultRepository results;

    blocTest<SolvedStepsCubit, List<SolvedStep>>(
      'load → la liste des étapes réussies',
      setUp: () async {
        // Une partie terminée (1 étape sur 2) avant l'ouverture de la carte.
        results = InMemoryResultRepository();
        await results.save(result(solvedSteps: 1, totalSteps: 2));
      },
      build: () => SolvedStepsCubit(reader(results: results)),
      act: (cubit) => cubit.load(),
      expect: () => [
        [isA<SolvedStep>().having((step) => step.name, 'name', 'Musée')],
      ],
    );

    blocTest<SolvedStepsCubit, List<SolvedStep>>(
      'aventures illisibles → liste vide, sans planter',
      build: () => SolvedStepsCubit(
        reader(
          adventures: FakeAdventureRepository(
            failure: const CacheFailure('Impossible de charger les aventures.'),
          ),
        ),
      ),
      seed: () => const [
        SolvedStep(
          adventureId: 'sbeitla',
          adventureTitle: 'Le secret de Sufetula',
          order: 1,
          name: 'Musée',
          position: (lat: 35.2400, lon: 9.1225),
        ),
      ],
      act: (cubit) => cubit.load(),
      expect: () => [isEmpty],
    );
  });
}
