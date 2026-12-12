import 'package:kenz/features/memories/domain/memory.dart';
import 'package:kenz/features/memories/domain/memory_repository.dart';

/// Faux dépôt de souvenirs, en mémoire, pour les tests.
class InMemoryMemoryRepository implements MemoryRepository {
  InMemoryMemoryRepository([List<Memory> initial = const []])
    : _memories = [...initial];

  final List<Memory> _memories;
  int _nextId = 1;

  @override
  Future<List<Memory>> getAll() async =>
      [..._memories]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<Memory?> getById(String id) async {
    for (final memory in _memories) {
      if (memory.id == id) return memory;
    }
    return null;
  }

  @override
  Future<Memory> add(MemoryDraft draft) async {
    final memory = draft.toMemory(
      id: 'm${_nextId++}',
      createdAt: DateTime(2026, 12, 12, 10).add(Duration(minutes: _nextId)),
    );
    _memories.add(memory);
    return memory;
  }

  @override
  Future<void> delete(String id) async =>
      _memories.removeWhere((memory) => memory.id == id);
}
