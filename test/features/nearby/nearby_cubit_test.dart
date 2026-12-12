import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/features/memories/domain/memory_locator.dart';
import 'package:kenz/features/nearby/presentation/nearby_cubit.dart';
import 'package:kenz/features/nearby/presentation/nearby_state.dart';

import '../../helpers/fake_nearby_sites_repository.dart';

void main() {
  const sbeitla = (lat: 35.2403, lon: 9.1197);

  NearbyCubit buildCubit(
    FakeNearbySitesRepository repository, {
    LocationAccess access = LocationAccess.granted,
  }) => NearbyCubit(
    repository,
    MemoryLocator(FakeLocationService(start: sbeitla, access: access)),
  );

  late FakeNearbySitesRepository repository;

  setUp(() => repository = FakeNearbySitesRepository());

  blocTest<NearbyCubit, NearbyState>(
    'position trouvée → sites autour du joueur',
    setUp: () => repository.sites = [forumSite, museumSite],
    build: () => buildCubit(repository),
    act: (cubit) => cubit.search(),
    expect: () => [
      const NearbySearching(),
      const NearbyLoaded([forumSite, museumSite]),
    ],
    verify: (_) => expect(repository.lastCenter, sbeitla),
  );

  blocTest<NearbyCubit, NearbyState>(
    'aucun site → NearbyEmpty',
    build: () => buildCubit(repository),
    act: (cubit) => cubit.search(),
    expect: () => [const NearbySearching(), const NearbyEmpty()],
  );

  blocTest<NearbyCubit, NearbyState>(
    'position refusée → message, sans appeler Wikipédia',
    build: () => buildCubit(repository, access: LocationAccess.denied),
    act: (cubit) => cubit.search(),
    expect: () => [const NearbySearching(), isA<NearbyError>()],
    verify: (_) => expect(repository.lastCenter, isNull),
  );

  blocTest<NearbyCubit, NearbyState>(
    'pas de réseau → le message de la Failure',
    setUp: () => repository.failure = const NetworkFailure('Hors ligne'),
    build: () => buildCubit(repository),
    act: (cubit) => cubit.search(),
    expect: () => [const NearbySearching(), const NearbyError('Hors ligne')],
  );
}
