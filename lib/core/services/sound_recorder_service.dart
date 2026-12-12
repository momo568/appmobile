import 'dart:async';

import 'package:noise_meter/noise_meter.dart';
import 'package:permission_handler/permission_handler.dart';

/// Mesure du niveau sonore avec le micro (défi `sound`).
///
/// Les widgets n'appellent jamais `noise_meter` directement : ils passent
/// par cette interface. Dans les tests (et sur émulateur, où le micro
/// marche mal), on la remplace par [FakeSoundRecorderService].
abstract interface class SoundRecorderService {
  /// Demande la permission du micro. `false` si le joueur refuse.
  Future<bool> requestPermission();

  /// Niveau sonore en décibels, plusieurs fois par seconde, tant qu'on
  /// écoute le flux.
  Stream<double> decibels();
}

/// Vraie mesure, avec les packages `noise_meter` et `permission_handler`.
class NoiseMeterSoundService implements SoundRecorderService {
  final NoiseMeter _meter = NoiseMeter();

  @override
  Future<bool> requestPermission() async =>
      (await Permission.microphone.request()).isGranted;

  @override
  Stream<double> decibels() => _meter.noise
      .map((reading) => reading.maxDecibel)
      // Silence total : le calcul peut donner « moins l'infini ».
      .where((decibels) => decibels.isFinite);
}

/// Faux micro : renvoie toujours [level] décibels, toutes les 100 ms.
class FakeSoundRecorderService implements SoundRecorderService {
  FakeSoundRecorderService({this.level = 60, this.granted = true});

  final double level;

  /// `false` pour simuler un micro refusé.
  final bool granted;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Stream<double> decibels() =>
      Stream.periodic(const Duration(milliseconds: 100), (_) => level);
}
