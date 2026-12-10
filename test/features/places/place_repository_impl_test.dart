import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/places/data/place_model.dart';
import 'package:kenz/features/places/data/place_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  group('PlaceRepositoryImpl (règle du cache de 7 jours)', () {
    const title = 'Sbeïtla';
    const cachedPlace = PlaceModel(title: title, extract: 'Version en cache');
    const freshPlace = PlaceModel(title: title, extract: 'Version Wikipédia');
    // Une fausse horloge : « maintenant » ne bouge pas pendant le test.
    final now = DateTime(2026, 12, 10, 12);

    late MockPlaceRemoteDataSource remote;
    late MockPlaceLocalDataSource local;
    late PlaceRepositoryImpl repository;

    setUp(() {
      remote = MockPlaceRemoteDataSource();
      local = MockPlaceLocalDataSource();
      repository = PlaceRepositoryImpl(
        remote: remote,
        local: local,
        clock: () => now,
      );
      when(() => local.save(title, freshPlace, now)).thenAnswer((_) async {});
    });

    test('cache de 3 jours : renvoyé sans appel réseau', () async {
      when(() => local.read(title)).thenReturn((
        place: cachedPlace,
        savedAt: now.subtract(const Duration(days: 3)),
      ));

      expect(await repository.getPlace(title), cachedPlace);
      verifyNever(() => remote.fetchSummary(any()));
    });

    test(
      'cache de 8 jours : on rappelle Wikipédia et on met le cache à jour',
      () async {
        when(() => local.read(title)).thenReturn((
          place: cachedPlace,
          savedAt: now.subtract(const Duration(days: 8)),
        ));
        when(() => remote.fetchSummary(title))
            .thenAnswer((_) async => freshPlace);

        expect(await repository.getPlace(title), freshPlace);
        verify(() => local.save(title, freshPlace, now)).called(1);
      },
    );

    test('pas de cache : appel réseau', () async {
      when(() => local.read(title)).thenReturn(null);
      when(() => remote.fetchSummary(title))
          .thenAnswer((_) async => freshPlace);

      expect(await repository.getPlace(title), freshPlace);
    });

    test(
      'pas de réseau mais un vieux cache : on garde le vieux cache',
      () async {
        when(() => local.read(title)).thenReturn((
          place: cachedPlace,
          savedAt: now.subtract(const Duration(days: 30)),
        ));
        when(() => remote.fetchSummary(title))
            .thenThrow(DioException(requestOptions: RequestOptions()));

        expect(await repository.getPlace(title), cachedPlace);
      },
    );

    test('pas de réseau et pas de cache : NetworkFailure', () async {
      when(() => local.read(title)).thenReturn(null);
      when(() => remote.fetchSummary(title))
          .thenThrow(DioException(requestOptions: RequestOptions()));

      expect(() => repository.getPlace(title), throwsA(isA<NetworkFailure>()));
    });
  });
}
