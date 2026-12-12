import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/memories/data/hive_memory_repository.dart';
import 'package:kenz/features/memories/data/memory_file_store.dart';
import 'package:kenz/features/memories/domain/memory.dart';

/// Faux rangement de fichiers : note les copies et les suppressions.
class FakeFileStore implements MemoryFileStore {
  final kept = <String>[];
  final removed = <String>[];

  @override
  Future<String> keep(String sourcePath) async {
    kept.add(sourcePath);
    return 'memories/$sourcePath';
  }

  @override
  Future<void> remove(String path) async => removed.add(path);
}

void main() {
  late Directory directory;
  late Box<dynamic> box;
  late FakeFileStore files;
  late DateTime clock;

  HiveMemoryRepository buildRepository() =>
      HiveMemoryRepository(box, files, now: () => clock);

  // Une vraie boîte Hive, dans un dossier temporaire supprimé après chaque test.
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kenz_memories_');
    Hive.init(directory.path);
    box = await Hive.openBox<dynamic>(HiveMemoryRepository.boxName);
    files = FakeFileStore();
    clock = DateTime(2026, 12, 12, 10);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await directory.delete(recursive: true);
  });

  test('ajoute un souvenir et le relit après un « redémarrage »', () async {
    // Arrange
    const draft = MemoryDraft(
      title: 'Capitole',
      note: 'Trois temples',
      photoPath: 'tmp/photo.jpg',
      position: (lat: 35.2403, lon: 9.1197),
      adventureId: 'sbeitla',
      stepName: 'Le Capitole',
    );

    // Act
    final saved = await buildRepository().add(draft);
    final reread = await buildRepository().getById(saved.id);

    // Assert : la photo a été copiée dans le dossier de l'appli.
    expect(files.kept, ['tmp/photo.jpg']);
    expect(reread, saved);
    expect(reread?.photoPath, 'memories/tmp/photo.jpg');
    expect(reread?.position, (lat: 35.2403, lon: 9.1197));
    expect(reread?.createdAt, clock);
  });

  test('règle 11 : un brouillon vide est refusé', () async {
    // Act + Assert
    await expectLater(
      buildRepository().add(const MemoryDraft(title: 'Vide')),
      throwsA(isA<CacheFailure>()),
    );
    expect(box.isEmpty, isTrue);
  });

  test('getAll : du plus récent au plus ancien', () async {
    // Arrange
    final repository = buildRepository();
    await repository.add(const MemoryDraft(note: 'premier'));
    clock = clock.add(const Duration(hours: 1));
    await repository.add(const MemoryDraft(note: 'deuxième'));

    // Act
    final memories = await repository.getAll();

    // Assert
    expect(memories.map((m) => m.note), ['deuxième', 'premier']);
  });

  test('delete supprime le souvenir et ses fichiers', () async {
    // Arrange
    final repository = buildRepository();
    final saved = await repository.add(
      const MemoryDraft(photoPath: 'p.jpg', audioPath: 'a.m4a'),
    );

    // Act
    await repository.delete(saved.id);

    // Assert
    expect(await repository.getById(saved.id), isNull);
    expect(files.removed, ['memories/p.jpg', 'memories/a.m4a']);
  });

  test('getById : souvenir inconnu → null', () async {
    expect(await buildRepository().getById('absent'), isNull);
  });

  group('entrée Hive abîmée', () {
    // Arrange commun : un vrai souvenir et une entrée illisible.
    Future<Memory> saveWithBrokenEntry() async {
      final saved = await buildRepository().add(
        const MemoryDraft(note: 'Le Capitole au coucher du soleil'),
      );
      await box.put('abime', {'id': 'abime', 'createdAt': 'pas une date'});
      return saved;
    }

    test('getById → null (« souvenir introuvable »), sans planter', () async {
      // Arrange
      await saveWithBrokenEntry();

      // Act + Assert
      expect(await buildRepository().getById('abime'), isNull);
    });

    test('getAll ignore l’entrée abîmée et garde les autres', () async {
      // Arrange
      final saved = await saveWithBrokenEntry();

      // Act
      final memories = await buildRepository().getAll();

      // Assert
      expect(memories, [saved]);
    });

    test('on peut quand même la supprimer', () async {
      // Arrange
      await saveWithBrokenEntry();

      // Act
      await buildRepository().delete('abime');

      // Assert
      expect(box.containsKey('abime'), isFalse);
      expect(files.removed, isEmpty);
    });
  });
}
