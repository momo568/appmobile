import 'package:speech_to_text/speech_to_text.dart';

/// Reconnaissance vocale (défi `voice`).
///
/// Les widgets n'appellent jamais `speech_to_text` directement : ils
/// passent par cette interface. Dans les tests (et sur émulateur), on la
/// remplace par [FakeSpeechService].
abstract interface class SpeechService {
  /// Prépare la reconnaissance et demande la permission du micro.
  /// Renvoie `false` si le micro est refusé ou si le téléphone ne sait pas
  /// reconnaître la voix.
  Future<bool> initialize();

  /// Écoute le joueur dans la langue [locale] (ex. `fr_FR`).
  ///
  /// [onResult] reçoit le texte reconnu, d'abord partiel puis final
  /// (`isFinal`). [onDone] est appelé quand l'écoute s'arrête toute seule
  /// sans résultat final (silence, erreur).
  Future<void> listen({
    required String locale,
    required void Function(String text, {required bool isFinal}) onResult,
    required void Function() onDone,
  });

  /// Arrête l'écoute.
  Future<void> stop();
}

/// Vraie reconnaissance vocale, avec le package `speech_to_text`.
class SpeechToTextService implements SpeechService {
  final SpeechToText _speech = SpeechToText();
  void Function()? _onDone;

  @override
  Future<bool> initialize() async {
    try {
      return await _speech.initialize(
        onStatus: (status) {
          // « done » : le téléphone a fini d'écouter.
          if (status == SpeechToText.doneStatus) _onDone?.call();
        },
        onError: (_) => _onDone?.call(),
      );
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> listen({
    required String locale,
    required void Function(String text, {required bool isFinal}) onResult,
    required void Function() onDone,
  }) async {
    _onDone = onDone;
    await _speech.listen(
      onResult: (result) =>
          onResult(result.recognizedWords, isFinal: result.finalResult),
      listenOptions: SpeechListenOptions(
        localeId: locale,
        listenFor: const Duration(seconds: 15),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
      ),
    );
  }

  @override
  Future<void> stop() => _speech.stop();
}

/// Fausse reconnaissance : « entend » toujours [heard].
class FakeSpeechService implements SpeechService {
  FakeSpeechService({this.heard = '', this.available = true});

  /// La phrase que le faux micro va « entendre ».
  final String heard;

  /// `false` pour simuler un micro refusé.
  final bool available;

  bool listening = false;

  @override
  Future<bool> initialize() async => available;

  @override
  Future<void> listen({
    required String locale,
    required void Function(String text, {required bool isFinal}) onResult,
    required void Function() onDone,
  }) async {
    listening = true;
    onResult(heard, isFinal: true);
    listening = false;
  }

  @override
  Future<void> stop() async => listening = false;
}
