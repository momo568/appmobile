import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/services/audio_note_service.dart';

/// Bloc « Note vocale » du formulaire : enregistrer, réécouter, retirer.
///
/// [onChanged] reçoit le chemin du fichier (ou `null` s'il est retiré).
class AudioNoteRecorder extends StatefulWidget {
  const AudioNoteRecorder({
    super.key,
    required this.audioPath,
    required this.onChanged,
    this.service,
  });

  final String? audioPath;
  final ValueChanged<String?> onChanged;

  /// `null` : le vrai micro, créé seulement au premier appui.
  final AudioNoteService? service;

  /// Une note vocale dure au plus une minute.
  static const Duration maxDuration = Duration(minutes: 1);

  @override
  State<AudioNoteRecorder> createState() => _AudioNoteRecorderState();
}

class _AudioNoteRecorderState extends State<AudioNoteRecorder> {
  AudioNoteService? _created;
  AudioNoteService get _service =>
      widget.service ?? (_created ??= DeviceAudioNoteService());

  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _recording = false;
  bool _playing = false;
  bool _denied = false;

  @override
  void dispose() {
    _timer?.cancel();
    // On libère seulement le service qu'on a créé nous-mêmes.
    _created?.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final started = await _service.startRecording();
    if (!mounted) return;
    if (!started) {
      setState(() => _denied = true);
      return;
    }
    setState(() {
      _recording = true;
      _denied = false;
      _elapsed = Duration.zero;
    });
    // Le compteur avance chaque seconde ; arrêt automatique à 1 minute.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
      if (_elapsed >= AudioNoteRecorder.maxDuration) _stop();
    });
  }

  Future<void> _stop() async {
    _timer?.cancel();
    final path = await _service.stopRecording();
    if (!mounted) return;
    setState(() => _recording = false);
    widget.onChanged(path);
  }

  Future<void> _togglePlay(String path) async {
    if (_playing) {
      await _service.stopPlaying();
      if (mounted) setState(() => _playing = false);
      return;
    }
    setState(() => _playing = true);
    await _service.play(
      path,
      onDone: () {
        if (mounted) setState(() => _playing = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final path = widget.audioPath;

    final Widget content;
    if (_recording) {
      content = Row(
        children: [
          Icon(Icons.fiber_manual_record, color: colors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                context.tr('Enregistrement… {time}', {
                  'time': context.duration(_elapsed),
                }),
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: _stop,
            icon: const Icon(Icons.stop),
            label: Text(context.tr('Arrêter')),
          ),
        ],
      );
    } else if (path != null) {
      content = Row(
        children: [
          IconButton.filledTonal(
            tooltip: _playing
                ? context.tr('Arrêter la lecture')
                : context.tr('Écouter la note vocale'),
            onPressed: () => _togglePlay(path),
            icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(context.tr('Note vocale enregistrée'))),
          TextButton.icon(
            onPressed: () {
              _service.stopPlaying();
              setState(() => _playing = false);
              widget.onChanged(null);
            },
            icon: const Icon(Icons.delete_outline),
            label: Text(context.tr('Retirer')),
          ),
        ],
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _start,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.mic),
            label: Text(context.tr('Enregistrer une note vocale')),
          ),
          if (_denied) ...[
            const SizedBox(height: 8),
            Text(
              context.tr(
                'Micro refusé : autorise le micro dans les réglages du '
                'téléphone pour ajouter une note vocale.',
              ),
              style: TextStyle(color: colors.error),
            ),
          ],
        ],
      );
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: content,
    );
  }
}

/// Bouton « Écouter » de l'écran de détail.
class AudioNotePlayer extends StatefulWidget {
  const AudioNotePlayer({super.key, required this.path, this.service});

  final String path;

  /// `null` : le vrai lecteur, créé seulement au premier appui.
  final AudioNoteService? service;

  @override
  State<AudioNotePlayer> createState() => _AudioNotePlayerState();
}

class _AudioNotePlayerState extends State<AudioNotePlayer> {
  AudioNoteService? _created;
  AudioNoteService get _service =>
      widget.service ?? (_created ??= DeviceAudioNoteService());

  bool _playing = false;

  @override
  void dispose() {
    _created?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _service.stopPlaying();
      if (mounted) setState(() => _playing = false);
      return;
    }
    setState(() => _playing = true);
    await _service.play(
      widget.path,
      onDone: () {
        if (mounted) setState(() => _playing = false);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: _toggle,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
      label: Text(
        _playing ? context.tr('Arrêter') : context.tr('Écouter la note vocale'),
      ),
    );
  }
}
