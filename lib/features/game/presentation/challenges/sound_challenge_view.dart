import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/services/sound_recorder_service.dart';
import '../../../adventures/domain/entities/challenge.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_status.dart';

/// Défi `sound` : faire du bruit (chanter, applaudir…) pendant au moins
/// 10 secondes, avec un pic assez fort.
///
/// Le niveau sonore vient d'un [SoundRecorderService] (un faux dans les
/// tests). La règle (durée, décibels) est dans `SoundChallenge.accepts`.
class SoundChallengeView extends StatefulWidget {
  const SoundChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    this.recorder,
  });

  final SoundChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  /// `null` : le vrai micro du téléphone.
  final SoundRecorderService? recorder;

  @override
  State<SoundChallengeView> createState() => _SoundChallengeViewState();
}

class _SoundChallengeViewState extends State<SoundChallengeView> {
  // Créé seulement au premier appui : aucun appel au micro à l'ouverture.
  late final SoundRecorderService _recorder =
      widget.recorder ?? NoiseMeterSoundService();

  static const Duration _tick = Duration(milliseconds: 100);

  StreamSubscription<double>? _subscription;
  Timer? _timer;

  AnswerStatus _status = AnswerStatus.pending;
  bool _recording = false;
  // Vrai pendant la demande du micro : un 2e appui rapide est ignoré.
  bool _starting = false;
  // Message si le micro est refusé ou en panne (`null` : tout va bien).
  String? _micMessage;
  Duration _recorded = Duration.zero;
  double _level = 0;
  double _peak = 0;
  String? _wrongMessage;

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  void _stopListening() {
    _timer?.cancel();
    _subscription?.cancel();
    _timer = null;
    _subscription = null;
  }

  Future<void> _start() async {
    if (_starting || _recording) return;
    _starting = true;
    try {
      await _startRecording();
    } finally {
      _starting = false;
    }
  }

  Future<void> _startRecording() async {
    final granted = await _recorder.requestPermission();
    if (!mounted) return;
    if (!granted) {
      setState(
        () => _micMessage =
            context.tr(
              'Micro refusé : autorise le micro dans les réglages du '
              'téléphone pour relever ce défi.',
            ),
      );
      return;
    }

    setState(() {
      _recording = true;
      _micMessage = null;
      _recorded = Duration.zero;
      _level = 0;
      _peak = 0;
    });
    _subscription = _recorder.decibels().listen(
      (decibels) {
        if (!mounted) return;
        setState(() {
          _level = decibels;
          if (decibels > _peak) _peak = decibels;
        });
      },
      // Micro déjà pris par une autre appli, ou en panne.
      onError: (Object _) => _onMicError(),
      cancelOnError: true,
    );
    // Le temps avance de 100 ms à chaque tic.
    _timer = Timer.periodic(_tick, (_) {
      if (!mounted) return;
      setState(() => _recorded += _tick);
      if (_recorded >= widget.challenge.requiredDuration) _finish();
    });
  }

  /// Le micro a planté : on arrête tout, sans compter d'erreur
  /// (pas d'attente de 30 s), et le joueur peut réessayer.
  void _onMicError() {
    _stopListening();
    if (!mounted) return;
    setState(() {
      _recording = false;
      _recorded = Duration.zero;
      _level = 0;
      _peak = 0;
      _micMessage = context.tr(
        'Micro indisponible : il est peut-être utilisé par une autre '
        'application. Ferme-la, puis réessaie.',
      );
    });
  }

  /// Fin de l'enregistrement (durée atteinte ou bouton « Arrêter »).
  void _finish() {
    // Déjà terminé : on n'appelle jamais onSolved / onFailed deux fois.
    if (!_recording) return;
    _stopListening();
    final challenge = widget.challenge;
    final correct = challenge.accepts(recorded: _recorded, peakDecibels: _peak);
    setState(() {
      _recording = false;
      _status = correct ? AnswerStatus.correct : AnswerStatus.wrong;
      _wrongMessage = _recorded < challenge.requiredDuration
          ? context.tr('Trop court : il faut au moins {n} secondes.', {
              'n': challenge.requiredDuration.inSeconds,
            })
          : context.tr('Pas assez fort : vise au moins {n} dB.', {
              'n': challenge.minDecibels.round(),
            });
    });
    if (correct) {
      widget.onSolved();
    } else {
      widget.onFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final challenge = widget.challenge;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final answered = _status != AnswerStatus.pending;
    final seconds = challenge.requiredDuration.inSeconds;
    final target = challenge.minDecibels.round();
    final reachedPeak = _peak >= challenge.minDecibels;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(
            'Fais du bruit pendant au moins {seconds} secondes, avec un pic '
            'à {target} dB : chante, récite ou applaudis !',
            {'seconds': seconds, 'target': target},
          ),
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        _Gauge(
          label: context.tr('Temps'),
          valueText: context.words('${_recorded.inSeconds} s / $seconds s'),
          progress: challenge.progress(_recorded),
          color: colorScheme.primary,
        ),
        const SizedBox(height: 12),
        _Gauge(
          label: context.tr('Volume'),
          valueText: context.tr('{level} dB · pic {peak} dB / {target} dB', {
            'level': _level.round(),
            'peak': _peak.round(),
            'target': target,
          }),
          // Barre de 0 à 100 dB.
          progress: (_level / 100).clamp(0, 1),
          color: reachedPeak ? colorScheme.primary : colorScheme.tertiary,
        ),
        if (_micMessage case final message?) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (_recording)
          OutlinedButton.icon(
            onPressed: _finish,
            icon: const Icon(Icons.stop),
            label: Text(context.tr('Arrêter')),
          )
        else
          FilledButton.icon(
            onPressed: answered ? null : _start,
            icon: const Icon(Icons.mic),
            label: Text(context.tr('Commencer l’enregistrement')),
          ),
        AnswerFeedback(status: _status, wrongMessage: _wrongMessage),
      ],
    );
  }
}

/// Une jauge : libellé, valeur en texte et barre de progression.
class _Gauge extends StatelessWidget {
  const _Gauge({
    required this.label,
    required this.valueText,
    required this.progress,
    required this.color,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: '$label : $valueText',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: textTheme.labelLarge),
              const Spacer(),
              Text(valueText, style: textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
