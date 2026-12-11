import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';

/// Contrat du service de boussole : la direction du haut du téléphone,
/// en degrés (0 = nord, 90 = est…).
abstract interface class CompassService {
  Stream<double> headings();
}

/// Vraie boussole du téléphone (package `flutter_compass`).
class FlutterCompassService implements CompassService {
  const FlutterCompassService();

  @override
  Stream<double> headings() async* {
    // `events` vaut null si le téléphone n'a pas de boussole (émulateur) :
    // le flux reste vide et l'écran de jeu garde le nord en haut.
    final events = FlutterCompass.events;
    if (events == null) return;
    await for (final event in events) {
      final heading = event.heading;
      if (heading != null) yield (heading + 360) % 360;
    }
  }
}

/// Fausse boussole pour les tests : on la tourne avec [turnTo].
class FakeCompassService implements CompassService {
  final _controller = StreamController<double>.broadcast();

  @override
  Stream<double> headings() => _controller.stream;

  void turnTo(double heading) => _controller.add(heading);

  Future<void> dispose() => _controller.close();
}
