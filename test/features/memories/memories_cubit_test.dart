import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/memories/domain/memory.dart';
import 'package:kenz/features/memories/domain/memory_repository.dart';
import 'package:kenz/features/memories/presentation/memories_cubit.dart';
import 'package:kenz/features/memories/presentation/memories_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/in_memory_memory_repository.dart';

class MockMemoryRepository extends Mock implements MemoryRepository {}

void main() {
  final forum = Memory(
    id: 'm1',
    createdAt: DateTime(2026, 12, 10),
    note: 'Le forum au soleil',
    position: (lat: 35.24, lon: 9.12),
  );

  blocTest<MemoriesCubit, MemoriesState>(
    'aucun souvenir → MemoriesEmpty',
    build: () => MemoriesCubit(InMemoryMemoryRepository()),
    act: (cubit) => cubit.load(),
    expect: () => [const MemoriesEmpty()],
  );

  blocTest<MemoriesCubit, MemoriesState>(
    'des souvenirs → MemoriesLoaded',
    build: () => MemoriesCubit(InMemoryMemoryRepository([forum])),
    act: (cubit) => cubit.load(),
    expect: () => [
      MemoriesLoaded([forum]),
    ],
  );

  blocTest<MemoriesCubit, MemoriesState>(
    'ajouter un souvenir met la liste à jour',
    build: () => MemoriesCubit(InMemoryMemoryRepository()),
    act: (cubit) async {
      await cubit.load();
      await cubit.add(const MemoryDraft(note: 'Théâtre'));
    },
    expect: () => [
      const MemoriesEmpty(),
      isA<MemoriesLoaded>().having(
        (state) => state.memories.single.note,
        'note',
        'Théâtre',
      ),
    ],
  );

  blocTest<MemoriesCubit, MemoriesState>(
    'supprimer le dernier souvenir → MemoriesEmpty',
    build: () => MemoriesCubit(InMemoryMemoryRepository([forum])),
    act: (cubit) async {
      await cubit.load();
      await cubit.delete('m1');
    },
    expect: () => [
      MemoriesLoaded([forum]),
      const MemoriesEmpty(),
    ],
  );

  blocTest<MemoriesCubit, MemoriesState>(
    'stockage en panne → MemoriesError avec le message',
    build: () {
      final repository = MockMemoryRepository();
      when(repository.getAll).thenThrow(const CacheFailure('Panne'));
      return MemoriesCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [const MemoriesError('Panne')],
  );

  test('MemoriesLoaded.located ne garde que les souvenirs placés', () {
    // Arrange
    final withoutPosition = Memory(
      id: 'm2',
      createdAt: DateTime(2026, 12, 11),
      note: 'Sans GPS',
    );

    // Act
    final state = MemoriesLoaded([forum, withoutPosition]);

    // Assert
    expect(state.located, [forum]);
  });
}
