import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kenz/features/game/data/hive_progress_repository.dart';
import 'package:kenz/features/game/domain/progress.dart';

import '../../helpers/adventure_fixtures.dart';

void main() {
  group('HiveProgressRepository (règle 8 : reprise)', () {
    late Directory directory;
    late Box<dynamic> box;

    // Une vraie boîte Hive, dans un dossier temporaire supprimé après chaque test.
    setUp(() async {
      directory = await Directory.systemTemp.createTemp('kenz_test_');
      Hive.init(directory.path);
      box = await Hive.openBox<dynamic>(HiveProgressRepository.boxName);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await directory.delete(recursive: true);
    });

    test(
      'règle 5 : l’attente de 30 s est relue après un redémarrage',
      () async {
        // Arrange : préparer
        final retryAt = DateTime(2026, 12, 12, 9, 0, 30);
        final progress = Progress.start(
          adventureId: 'sbeitla',
          startedAt: DateTime(2026, 12, 12, 9),
        ).waitUntil(retryAt);

        // Act : agir, une seule action
        await HiveProgressRepository(box).save(progress);

        // Assert : vérifier
        expect(HiveProgressRepository(box).load('sbeitla')?.retryAt, retryAt);
      },
    );

    test('aventure jamais commencée : pas de progression', () {
      expect(HiveProgressRepository(box).load('sbeitla'), isNull);
    });

    test(
      'relit la progression sauvegardée, comme après un redémarrage',
      () async {
        // Arrange : préparer
        final adventure = buildAdventure();
        final progress = Progress.start(
          adventureId: adventure.id,
          startedAt: DateTime(2026, 12, 12, 9),
        ).withHint().solve(adventure.steps.first);

        // Act : agir, une seule action
        await HiveProgressRepository(box).save(progress);

        // Assert : vérifier (un nouveau repository sur la même boîte).
        // On compare les valeurs : l'objet relu est un ProgressModel.
        final loaded = HiveProgressRepository(box).load(adventure.id);
        expect(loaded, isA<Progress>());
        expect(loaded?.props, progress.props);
      },
    );

    test('efface la progression d’une aventure terminée', () async {
      final repository = HiveProgressRepository(box);
      await repository.save(
        Progress.start(adventureId: 'sbeitla', startedAt: DateTime(2026)),
      );

      await repository.clear('sbeitla');

      expect(repository.load('sbeitla'), isNull);
    });

    test('retient la dernière aventure jouée, même terminée', () async {
      // Arrange : préparer
      final now = DateTime(2027, 1, 2, 10);
      final repository = HiveProgressRepository(box, now: () => now);
      expect(repository.lastPlayed, isNull);

      // Act : Sfax, puis Sbeitla, qui se termine.
      await repository.save(
        Progress.start(adventureId: 'sfax', startedAt: now),
      );
      await repository.save(
        Progress.start(adventureId: 'sbeitla', startedAt: now),
      );
      await repository.clear('sbeitla');

      // Assert : relu par un nouveau repository, comme après un redémarrage.
      expect(HiveProgressRepository(box).lastPlayed, (
        adventureId: 'sbeitla',
        at: now,
      ));
    });

    test('une sauvegarde abîmée est ignorée', () async {
      await box.put('sbeitla', {'score': 'pas un nombre'});

      expect(HiveProgressRepository(box).load('sbeitla'), isNull);
    });
  });
}
