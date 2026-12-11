import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Contrat du service de vibrations (jeu « chaud / froid »).
abstract interface class VibrationService {
  /// Petite vibration courte : un « bip » du jeu chaud / froid.
  Future<void> pulse();

  /// Vibration de réussite : étape débloquée ou réussie.
  Future<void> success();
}

/// Vraies vibrations (package `vibration`).
///
/// Si le téléphone ne sait pas vibrer, on utilise le retour haptique
/// de Flutter (`HapticFeedback`).
class DeviceVibrationService implements VibrationService {
  const DeviceVibrationService();

  @override
  Future<void> pulse() async {
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 60);
    } else {
      await HapticFeedback.lightImpact();
    }
  }

  @override
  Future<void> success() async {
    if (await Vibration.hasVibrator()) {
      // Pause, vibration, pause, vibration (en millisecondes).
      await Vibration.vibrate(pattern: const [0, 120, 100, 240]);
    } else {
      await HapticFeedback.heavyImpact();
    }
  }
}

/// Fausses vibrations pour les tests : elles sont seulement comptées.
class FakeVibrationService implements VibrationService {
  int pulses = 0;
  int successes = 0;

  @override
  Future<void> pulse() async => pulses++;

  @override
  Future<void> success() async => successes++;
}
