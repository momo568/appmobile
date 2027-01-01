import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/places/domain/place.dart';
import 'package:kenz/features/places/presentation/place_cubit.dart';
import 'package:kenz/features/places/presentation/place_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  group('PlaceCubit', () {
    const place = Place(title: 'Sbeïtla', extract: 'Ville romaine.');
    late MockPlaceRepository repository;

    setUp(() => repository = MockPlaceRepository());

    blocTest<PlaceCubit, PlaceState>(
      'émet PlaceLoaded quand Wikipédia répond',
      setUp: () =>
          when(() => repository.getPlace('Sbeïtla'))
              .thenAnswer((_) async => place),
      build: () => PlaceCubit(repository),
      act: (cubit) => cubit.load('Sbeïtla'),
      expect: () => [const PlaceLoaded(place)],
    );

    blocTest<PlaceCubit, PlaceState>(
      'émet PlaceError avec le message de la Failure',
      setUp: () =>
          when(() => repository.getPlace('Sbeïtla'))
              .thenThrow(const NetworkFailure()),
      build: () => PlaceCubit(repository),
      act: (cubit) => cubit.load('Sbeïtla'),
      expect: () => [const PlaceError('Problème de connexion au réseau.')],
    );

    blocTest<PlaceCubit, PlaceState>(
      'Réessayer après une erreur : chargement puis résultat',
      setUp: () =>
          when(() => repository.getPlace('Sbeïtla'))
              .thenAnswer((_) async => place),
      build: () => PlaceCubit(repository),
      seed: () => const PlaceError('Problème de connexion au réseau.'),
      act: (cubit) => cubit.load('Sbeïtla'),
      expect: () => [const PlaceLoading(), const PlaceLoaded(place)],
    );

    test('écran fermé avant la réponse : aucune erreur', () async {
      // Arrange : préparer (Wikipédia ne répond pas encore)
      final answer = Completer<Place>();
      when(() => repository.getPlace('Sbeïtla'))
          .thenAnswer((_) => answer.future);
      final cubit = PlaceCubit(repository);
      final loading = cubit.load('Sbeïtla');

      // Act : agir, l'écran se ferme puis la réponse arrive
      await cubit.close();
      answer.complete(place);

      // Assert : vérifier
      await expectLater(loading, completes);
      expect(cubit.state, const PlaceLoading());
    });
  });
}
