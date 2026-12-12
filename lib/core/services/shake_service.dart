import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

/// Contrat du service « secouer » : un événement à chaque secousse du
/// téléphone (règle 4 : secouer donne un indice).
abstract interface class ShakeService {
  Stream<void> shakes();
}

/// Reconnaît une secousse dans les mesures de l'accéléromètre.
///
/// Logique pure (pas de capteur) : testée par des tests unitaires.
/// - Une secousse = une accélération plus forte que [threshold] fois la
///   pesanteur (téléphone posé : 1 g ; secoué : plus de 2,7 g).
/// - Après une secousse, on ignore les mesures pendant [pause] : un
///   mouvement de va-et-vient ne donne qu'**un** indice.
class ShakeDetector {
  ShakeDetector({
    this.threshold = 2.7,
    this.pause = const Duration(milliseconds: 1500),
  });

  /// Pesanteur terrestre, en m/s².
  static const double gravity = 9.81;

  /// Seuil, en g.
  final double threshold;
  final Duration pause;

  DateTime? _lastShake;

  /// Vrai si la mesure ([x], [y], [z] en m/s², reçue à [time]) est une
  /// nouvelle secousse.
  bool isShake(double x, double y, double z, DateTime time) {
    final gForce = math.sqrt(x * x + y * y + z * z) / gravity;
    if (gForce < threshold) return false;
    final last = _lastShake;
    if (last != null && time.difference(last) < pause) return false;
    _lastShake = time;
    return true;
  }
}

/// Vrai accéléromètre du téléphone (package `sensors_plus`).
class AccelerometerShakeService implements ShakeService {
  const AccelerometerShakeService();

  @override
  Stream<void> shakes() {
    final detector = ShakeDetector();
    return accelerometerEventStream()
        .where(
          (event) =>
              detector.isShake(event.x, event.y, event.z, event.timestamp),
        )
        .map((_) {});
  }
}

/// Pas de secousse du tout : pour les tests qui n'en ont pas besoin.
class NoShakeService implements ShakeService {
  const NoShakeService();

  @override
  Stream<void> shakes() => const Stream.empty();
}

/// Fausse secousse pour les tests : on « secoue » avec [shake].
class FakeShakeService implements ShakeService {
  final _controller = StreamController<void>.broadcast();

  @override
  Stream<void> shakes() => _controller.stream;

  void shake() => _controller.add(null);

  Future<void> dispose() => _controller.close();
}
