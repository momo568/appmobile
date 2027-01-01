import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_step.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/domain/progress.dart';
import 'package:kenz/features/memories/domain/adventure_on_map.dart';
import 'package:kenz/features/memories/domain/solved_step.dart';
import 'package:kenz/features/memories/domain/solved_steps_reader.dart';
import 'package:kenz/features/memories/presentation/solved_steps_cubit.dart';
import 'package:kenz/features/memories/presentation/solved_steps_state.dart';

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
      final onMap = await reader(progress: progress).read();

      // Assert
      expect(onMap, [
        const AdventureOnMap(
          id: 'sbeitla',
          city: 'Sbeitla',
          location: (lat: 35.2403, lon: 9.1197),
          steps: [
            SolvedStep(
              adventureId: 'sbeitla',
              adventureTitle: 'Le secret de Sufetula',
              order: 1,
              name: 'Musée',
              position: (lat: 35.2400, lon: 9.1225),
            ),
          ],
        ),
      ]);
    });

    test('aventure terminée → ses N premières étapes', () async {
      // Arrange : partie terminée avec les 2 étapes réussies.
      final results = InMemoryResultRepository();
      await results.save(result(solvedSteps: 2, totalSteps: 2));

      // Act
      final onMap = await reader(results: results).read();

      // Assert
      expect(onMap.single.steps.map((step) => step.name), ['Musée', 'Forum']);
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
      final onMap = await reader(results: results, progress: progress).read();

      // Assert
      expect(onMap.single.steps, hasLength(2));
    });

    test('aventure ouverte, sans étape réussie → sur la carte', () async {
      final progress = InMemoryProgressRepository(
        Progress.start(adventureId: 'sbeitla', startedAt: startedAt),
      );

      final onMap = await reader(progress: progress).read();

      expect(onMap.single.city, 'Sbeitla');
      expect(onMap.single.steps, isEmpty);
    });

    test('résultat d’une aventure retirée du JSON → ignoré', () async {
      final results = InMemoryResultRepository();
      await results.save(result(adventureId: 'carthage', solvedSteps: 3));

      expect(await reader(results: results).read(), isEmpty);
    });
  });

  group('SolvedStepsCubit', () {
    late InMemoryResultRepository results;

    blocTest<SolvedStepsCubit, SolvedStepsState>(
      'load → la liste des étapes réussies',
      setUp: () async {
        // Une partie terminée (1 étape sur 2) avant l'ouverture de la carte.
        results = InMemoryResultRepository();
        await results.save(result(solvedSteps: 1, totalSteps: 2));
      },
      build: () => SolvedStepsCubit(reader(results: results)),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SolvedStepsState>().having(
          (state) => state.steps.map((step) => step.name),
          'étapes',
          ['Musée'],
        ),
      ],
    );

    blocTest<SolvedStepsCubit, SolvedStepsState>(
      'aventures illisibles → liste vide, sans planter',
      build: () => SolvedStepsCubit(
        reader(
          adventures: FakeAdventureRepository(
            failure: const CacheFailure('Impossible de charger les aventures.'),
          ),
        ),
      ),
      seed: () => const SolvedStepsState(
        adventures: [
          AdventureOnMap(
            id: 'sbeitla',
            city: 'Sbeitla',
            location: (lat: 35.2403, lon: 9.1197),
            steps: [],
          ),
        ],
      ),
      act: (cubit) => cubit.load(),
      expect: () => [const SolvedStepsState()],
    );
  });

  group('la ville montrée par la carte', () {
    const gate = (lat: 34.7347, lon: 10.7622);
    final sbeitla = buildAdventure();
    final sfax = buildAdventure(
      id: 'sfax',
      title: 'Le secret de Taparura',
      city: 'Sfax',
      governorate: 'Sfax',
      steps: const [
        AdventureStep(
          order: 1,
          name: 'Bab Diwan',
          location: gate,
          riddle: 'La porte de la mer.',
          hints: [],
          challenge: GpsChallenge(),
          letter: 'T',
        ),
      ],
    );
    late InMemoryProgressRepository progress;
    late SolvedStepsCubit cubit;

    /// Le joueur réussit la première étape de Sfax, puis ouvre la carte.
    setUp(() async {
      progress = InMemoryProgressRepository(
        Progress.start(
          adventureId: 'sfax',
          startedAt: startedAt,
        ).solve(sfax.steps.first),
      );
      cubit = SolvedStepsCubit(
        reader(
          adventures: FakeAdventureRepository(adventures: [sbeitla, sfax]),
          progress: progress,
        ),
      );
      await cubit.load();
    });

    tearDown(() => cubit.close());

    Future<void> playSbeitla() => progress.save(
      Progress.start(adventureId: 'sbeitla', startedAt: startedAt),
    );

    test('après une partie à Sfax, la carte montre Sfax', () {
      expect(cubit.state.selectedId, 'sfax');
      expect(cubit.state.focus, [gate]);
    });

    test('entrer dans Sbeitla fait passer la carte à Sbeitla', () async {
      await playSbeitla();
      await cubit.load();

      expect(cubit.state.selectedId, 'sbeitla');
      // Aucune étape réussie : la carte va sur le site.
      expect(cubit.state.focus, [sbeitla.location]);
      // Le drapeau de Sfax reste sur la carte.
      expect(cubit.state.steps.map((step) => step.name), ['Bab Diwan']);
    });

    test('sans nouvelle partie, le choix du joueur est gardé', () async {
      cubit.select(null);
      await cubit.load();

      expect(cubit.state.selectedId, isNull);
      expect(cubit.state.focus, isNull);
    });

    test('rejouer à une ville la montre de nouveau', () async {
      await playSbeitla();
      await cubit.load();
      cubit.select('sfax');
      await playSbeitla();
      await cubit.load();

      expect(cubit.state.selectedId, 'sbeitla');
    });
  });
}
