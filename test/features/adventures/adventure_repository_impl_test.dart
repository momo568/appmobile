import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/adventures/data/datasources/adventure_local_data_source.dart';
import 'package:kenz/features/adventures/data/datasources/adventure_remote_data_source.dart';
import 'package:kenz/features/adventures/data/models/adventure_model.dart';
import 'package:kenz/features/adventures/data/repositories/adventure_repository_impl.dart';

import '../../helpers/adventure_fixtures.dart';

/// Une aventure du domain transformée en modèle (mêmes valeurs).
AdventureModel modelWithId(String id) {
  final a = buildAdventure(id: id);
  return AdventureModel(
    id: a.id,
    title: a.title,
    city: a.city,
    governorate: a.governorate,
    difficulty: a.difficulty,
    durationMinutes: a.durationMinutes,
    wikiTitle: a.wikiTitle,
    location: a.location,
    image: a.image,
    description: a.description,
    secretCode: a.secretCode,
    coordsVerified: a.coordsVerified,
    steps: a.steps,
  );
}

class FakeRemote implements AdventureRemoteDataSource {
  FakeRemote({this.fails = false});

  bool fails;
  int calls = 0;

  @override
  Future<List<AdventureModel>> fetchAdventures() async {
    calls++;
    if (fails) {
      throw DioException(requestOptions: RequestOptions(path: '/'));
    }
    return [modelWithId('en-ligne')];
  }
}

class FakeLocal implements AdventureLocalDataSource {
  FakeLocal({this.fails = false});

  final bool fails;

  @override
  Future<List<AdventureModel>> loadAdventures() async {
    if (fails) throw const FormatException('fichier abîmé');
    return [modelWithId('copie-locale')];
  }
}

void main() {
  group('AdventureRepositoryImpl', () {
    test('utilise notre API quand le réseau marche', () async {
      final repository = AdventureRepositoryImpl(FakeRemote(), FakeLocal());

      final catalog = await repository.getAdventures();

      expect(catalog.isOffline, isFalse);
      expect(catalog.adventures.single.id, 'en-ligne');
    });

    test(
      'charge la copie locale si le réseau échoue (hors connexion)',
      () async {
        final repository = AdventureRepositoryImpl(
          FakeRemote(fails: true),
          FakeLocal(),
        );

        final catalog = await repository.getAdventures();

        expect(catalog.isOffline, isTrue);
        expect(catalog.adventures.single.id, 'copie-locale');
      },
    );

    test('lance une CacheFailure si les deux sources échouent', () {
      final repository = AdventureRepositoryImpl(
        FakeRemote(fails: true),
        FakeLocal(fails: true),
      );

      expect(repository.getAdventures(), throwsA(isA<CacheFailure>()));
    });

    test('garde les aventures en mémoire, sauf si on force', () async {
      final remote = FakeRemote();
      final repository = AdventureRepositoryImpl(remote, FakeLocal());

      await repository.getAdventures();
      await repository.getAdventureById('en-ligne');
      expect(remote.calls, 1);

      await repository.getAdventures(forceRefresh: true);
      expect(remote.calls, 2);
    });

    test('getAdventureById renvoie null pour un id inconnu', () async {
      final repository = AdventureRepositoryImpl(FakeRemote(), FakeLocal());

      expect(await repository.getAdventureById('en-ligne'), isNotNull);
      expect(await repository.getAdventureById('atlantide'), isNull);
    });
  });
}
