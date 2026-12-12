import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/nearby/data/nearby_site_model.dart';
import 'package:kenz/features/nearby/data/nearby_sites_remote_data_source.dart';
import 'package:kenz/features/nearby/data/nearby_sites_repository_impl.dart';

/// Réponse de la géorecherche Wikipédia (raccourcie).
const Map<String, dynamic> geosearchJson = {
  'batchcomplete': '',
  'query': {
    'geosearch': [
      {
        'pageid': 2,
        'ns': 0,
        'title': 'Musée de Sbeïtla',
        'lat': 35.24,
        'lon': 9.1225,
        'dist': 1250.3,
        'primary': '',
      },
      {
        'pageid': 1,
        'ns': 0,
        'title': 'Forum de Sufetula',
        'lat': 35.2398,
        'lon': 9.1199,
        'dist': 420,
        'primary': '',
      },
    ],
  },
};

/// Dio qui ne va jamais sur Internet : il répond [data] (ou une erreur
/// réseau) et garde la dernière requête dans [requests].
Dio fakeDio(List<RequestOptions> requests, {Object? data, bool fail = false}) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        if (fail) {
          handler.reject(
            DioException.connectionError(
              requestOptions: options,
              reason: 'Pas de réseau',
            ),
          );
        } else {
          handler.resolve(Response(requestOptions: options, data: data));
        }
      },
    ),
  );
  return dio;
}

void main() {
  group('NearbySiteModel', () {
    test('lit les sites de la réponse Wikipédia', () {
      // Act
      final sites = NearbySiteModel.listFromJson(geosearchJson);

      // Assert
      expect(sites, hasLength(2));
      expect(sites.first.title, 'Musée de Sbeïtla');
      expect(sites.first.position, (lat: 35.24, lon: 9.1225));
      expect(sites.last.distanceMeters, 420.0);
    });

    test('une entrée incomplète est ignorée, sans planter', () {
      final sites = NearbySiteModel.listFromJson({
        'query': {
          'geosearch': [
            {'pageid': 3, 'title': 'Sans coordonnées'},
          ],
        },
      });

      expect(sites, isEmpty);
    });

    test('réponse sans « query » → liste vide', () {
      expect(NearbySiteModel.listFromJson({'error': 'x'}), isEmpty);
    });
  });

  group('NearbySitesRemoteDataSource', () {
    test('appelle la géorecherche avec la position et 10 km', () async {
      // Arrange
      final requests = <RequestOptions>[];
      final remote = NearbySitesRemoteDataSource(
        fakeDio(requests, data: geosearchJson),
      );

      // Act
      await remote.fetchAround((lat: 35.2403, lon: 9.1197));

      // Assert
      final query = requests.single.queryParameters;
      expect(requests.single.uri.host, 'fr.wikipedia.org');
      expect(query['list'], 'geosearch');
      expect(query['gscoord'], '35.2403|9.1197');
      expect(query['gsradius'], 10000);
      expect(query['format'], 'json');
    });
  });

  group('NearbySitesRepositoryImpl', () {
    test('trie les sites du plus proche au plus loin', () async {
      // Arrange
      final repository = NearbySitesRepositoryImpl(
        NearbySitesRemoteDataSource(fakeDio([], data: geosearchJson)),
      );

      // Act
      final sites = await repository.around((lat: 35.2403, lon: 9.1197));

      // Assert
      expect(sites.map((site) => site.title), [
        'Forum de Sufetula',
        'Musée de Sbeïtla',
      ]);
    });

    test('pas de réseau → NetworkFailure avec un message clair', () {
      final repository = NearbySitesRepositoryImpl(
        NearbySitesRemoteDataSource(fakeDio([], fail: true)),
      );

      expect(
        () => repository.around((lat: 35.2403, lon: 9.1197)),
        throwsA(
          isA<NetworkFailure>().having(
            (failure) => failure.message,
            'message',
            contains('Pas de connexion'),
          ),
        ),
      );
    });
  });
}
