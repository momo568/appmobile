import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kenz/features/places/data/place_local_data_source.dart';
import 'package:kenz/features/places/data/place_model.dart';

void main() {
  group('PlaceLocalDataSource (Hive)', () {
    late Directory directory;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('kenz_places_');
      Hive.init(directory.path);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await directory.delete(recursive: true);
    });

    test(
      'relit un lieu enregistré, même après fermeture de la boîte',
      () async {
        const place = PlaceModel(
          title: 'Sbeïtla',
          extract: 'Ville romaine.',
          thumbnailUrl: 'https://upload.wikimedia.org/sbeitla.jpg',
          coordinates: (lat: 35.24, lon: 9.12),
        );
        final savedAt = DateTime(2026, 12, 10, 12);

        var box = await Hive.openBox<dynamic>(PlaceLocalDataSource.boxName);
        await PlaceLocalDataSource(box).save('Sbeïtla', place, savedAt);
        // Comme si l'application était fermée puis rouverte.
        await box.close();
        box = await Hive.openBox<dynamic>(PlaceLocalDataSource.boxName);

        final cached = PlaceLocalDataSource(box).read('Sbeïtla');

        expect(cached?.place, place);
        expect(cached?.savedAt, savedAt);
      },
    );

    test('rien en cache : null', () async {
      final box = await Hive.openBox<dynamic>(PlaceLocalDataSource.boxName);
      expect(PlaceLocalDataSource(box).read('Carthage'), isNull);
    });
  });
}
