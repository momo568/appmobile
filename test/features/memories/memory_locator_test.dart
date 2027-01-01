import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/features/memories/domain/memory_locator.dart';

/// Faux GPS qui ne donne jamais de position (ex. dans un bâtiment).
class SilentLocationService implements LocationService {
  @override
  Future<LocationAccess> requestAccess() async => LocationAccess.granted;

  @override
  Stream<LocationFix> positions() => const Stream.empty();

  @override
  Future<LocationFix?> lastKnown() async => null;
}

void main() {
  const forum = (lat: 35.2398, lon: 9.1199);

  test('position précise trouvée → PositionFound', () async {
    // Arrange
    final gps = FakeLocationService(start: forum, accuracy: 8);

    // Act
    final result = await MemoryLocator(gps).locate();

    // Assert
    expect(result, isA<PositionFound>());
    expect((result as PositionFound).position, forum);
  });

  test('une position trop imprécise (> 50 m) est ignorée', () async {
    // Arrange : d'abord 120 m de précision, puis 10 m un peu plus loin.
    final gps = FakeLocationService(start: forum, accuracy: 120);
    const better = (lat: 35.2400, lon: 9.1200);

    // Act
    final pending = MemoryLocator(gps).locate();
    await Future<void>.delayed(Duration.zero);
    gps.moveTo(better, accuracy: 10);
    final result = await pending;

    // Assert
    expect((result as PositionFound).position, better);
  });

  test('GPS muet : la dernière position connue sert si c’est permis', () {
    fakeAsync((async) {
      // Arrange : aucune nouvelle position, mais une ancienne.
      final gps = FakeLocationService(last: (position: forum, accuracy: 900));
      LocateResult? nearby;
      LocateResult? memory;

      // Act
      MemoryLocator(
        gps,
        acceptLastKnown: true,
      ).locate().then((result) => nearby = result);
      MemoryLocator(gps).locate().then((result) => memory = result);
      async.elapse(const Duration(seconds: 11));

      // Assert : acceptée pour une recherche, jamais pour un souvenir.
      expect(nearby, isA<PositionFound>());
      expect(memory, isA<PositionNotFound>());
    });
  });

  test('permission refusée → message, sans attendre le GPS', () async {
    // Arrange
    final gps = FakeLocationService(
      start: forum,
      access: LocationAccess.denied,
    );

    // Act
    final result = await MemoryLocator(gps).locate();

    // Assert
    expect(result, isA<PositionNotFound>());
    expect((result as PositionNotFound).message, contains('sans position'));
  });

  test('permission bloquée → renvoie vers les réglages', () async {
    final gps = FakeLocationService(access: LocationAccess.deniedForever);

    final result = await MemoryLocator(gps).locate();

    expect((result as PositionNotFound).message, contains('réglages'));
  });

  test('GPS désactivé → demande de l’activer', () async {
    final gps = FakeLocationService(access: LocationAccess.serviceDisabled);

    final result = await MemoryLocator(gps).locate();

    expect((result as PositionNotFound).message, contains('désactivé'));
  });

  test('aucune position en 10 s → « introuvable »', () {
    fakeAsync((async) {
      // Arrange : le faux GPS ne bouge jamais.
      final gps = FakeLocationService();
      LocateResult? result;

      // Act
      MemoryLocator(gps).locate().then((value) => result = value);
      async.elapse(const Duration(seconds: 11));

      // Assert
      expect((result as PositionNotFound?)?.message, contains('introuvable'));
    });
  });

  test('flux fermé sans position → « introuvable »', () async {
    final result = await MemoryLocator(SilentLocationService()).locate();

    expect((result as PositionNotFound).message, contains('introuvable'));
  });
}
