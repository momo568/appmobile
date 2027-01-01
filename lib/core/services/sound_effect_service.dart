import 'package:audioplayers/audioplayers.dart';

/// Effets sonores du jeu (réglage « Sons »).
///
/// Les widgets n'appellent jamais `audioplayers` directement : ils passent
/// par cette interface. Dans les tests, on la remplace par
/// [FakeSoundEffectService].
abstract interface class SoundEffectService {
  /// Petite mélodie quand le coffre au trésor s'ouvre.
  Future<void> treasure();
}

/// Vraie version : joue un fichier de `assets/sounds/`.
class AssetSoundEffectService implements SoundEffectService {
  const AssetSoundEffectService();

  @override
  Future<void> treasure() async {
    try {
      final player = AudioPlayer();
      // `release` : Android libère le son tout seul à la fin.
      await player.setReleaseMode(ReleaseMode.release);
      await player.play(AssetSource('sounds/tresor.wav'));
    } on Object {
      // Un son raté ne doit jamais empêcher d'ouvrir le trésor.
    }
  }
}

/// Aucun son : pour les tests qui n'en ont pas besoin.
class NoSoundEffectService implements SoundEffectService {
  const NoSoundEffectService();

  @override
  Future<void> treasure() async {}
}

/// Fausse version pour les tests : les sons sont seulement comptés.
class FakeSoundEffectService implements SoundEffectService {
  int treasures = 0;

  @override
  Future<void> treasure() async => treasures++;
}
