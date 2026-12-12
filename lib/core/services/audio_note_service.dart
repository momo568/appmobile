import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Note vocale d'un souvenir : enregistrer, puis réécouter.
///
/// Les widgets n'appellent jamais `record` ni `audioplayers` directement :
/// ils passent par cette interface. Dans les tests, on la remplace par
/// [FakeAudioNoteService].
abstract interface class AudioNoteService {
  /// Demande le micro et commence l'enregistrement.
  /// Renvoie `false` si le micro est refusé.
  Future<bool> startRecording();

  /// Arrête l'enregistrement et renvoie le chemin du fichier.
  Future<String?> stopRecording();

  /// Lit le fichier [path]. [onDone] est appelé à la fin de la lecture.
  Future<void> play(String path, {required void Function() onDone});

  Future<void> stopPlaying();

  /// Libère le micro et le lecteur (à appeler dans `dispose`).
  Future<void> dispose();
}

/// Vraie version : `record` pour enregistrer, `audioplayers` pour lire.
class DeviceAudioNoteService implements AudioNoteService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completion;

  @override
  Future<bool> startRecording() async {
    if (!await _recorder.hasPermission()) return false;
    // Fichier temporaire : il sera copié avec le souvenir à l'enregistrement.
    final folder = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    await _recorder.start(
      // AAC mono : bonne qualité pour la voix, petit fichier.
      const RecordConfig(numChannels: 1, bitRate: 64000),
      path: '${folder.path}/note_$stamp.m4a',
    );
    return true;
  }

  @override
  Future<String?> stopRecording() => _recorder.stop();

  @override
  Future<void> play(String path, {required void Function() onDone}) async {
    await _completion?.cancel();
    _completion = _player.onPlayerComplete.listen((_) => onDone());
    await _player.play(DeviceFileSource(path));
  }

  @override
  Future<void> stopPlaying() => _player.stop();

  @override
  Future<void> dispose() async {
    await _completion?.cancel();
    await _recorder.dispose();
    await _player.dispose();
  }
}

/// Fausse version : « enregistre » sans micro et « lit » sans son.
class FakeAudioNoteService implements AudioNoteService {
  FakeAudioNoteService({this.granted = true});

  /// `false` pour simuler un micro refusé.
  final bool granted;

  bool recording = false;
  String? playing;
  void Function()? _onDone;

  @override
  Future<bool> startRecording() async => recording = granted;

  @override
  Future<String?> stopRecording() async {
    recording = false;
    return 'note_test.m4a';
  }

  @override
  Future<void> play(String path, {required void Function() onDone}) async {
    playing = path;
    _onDone = onDone;
  }

  /// Simule la fin de la lecture.
  void finishPlaying() {
    playing = null;
    _onDone?.call();
  }

  @override
  Future<void> stopPlaying() async => playing = null;

  @override
  Future<void> dispose() async {}
}
