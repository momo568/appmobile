import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kenz/features/profile/data/hive_result_repository.dart';

import '../../helpers/profile_fixtures.dart';

void main() {
  late Directory directory;
  late Box<dynamic> box;

  // Une vraie boîte Hive, dans un dossier temporaire supprimé après chaque test.
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('kenz_results_');
    Hive.init(directory.path);
    box = await Hive.openBox<dynamic>(HiveResultRepository.boxName);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await directory.delete(recursive: true);
  });

  test('enregistre une partie et la relit à l’identique', () async {
    // Arrange
    final played = result(
      hintsUsed: 2,
      duration: const Duration(hours: 1, minutes: 5, seconds: 9),
    );

    // Act
    await HiveResultRepository(box).save(played);
    final reread = await HiveResultRepository(box).getAll();

    // Assert
    expect(reread, [played]);
  });

  test('la même partie enregistrée deux fois : pas de doublon', () async {
    // Arrange
    final repository = HiveResultRepository(box);

    // Act
    await repository.save(result());
    await repository.save(result());

    // Assert
    expect(await repository.getAll(), hasLength(1));
  });

  test('du plus récent au plus ancien', () async {
    // Arrange
    final older = result(finishedAt: DateTime(2026, 12, 1));
    final newer = result(finishedAt: DateTime(2026, 12, 9));
    final repository = HiveResultRepository(box);

    // Act
    await repository.save(older);
    await repository.save(newer);

    // Assert
    expect(await repository.getAll(), [newer, older]);
  });

  test('une entrée abîmée est ignorée, sans planter', () async {
    // Arrange
    final repository = HiveResultRepository(box);
    await repository.save(result());
    await box.put('abime', {'adventureId': 'sbeitla', 'score': 'cent'});

    // Act + Assert
    expect(await repository.getAll(), [result()]);
  });
}
