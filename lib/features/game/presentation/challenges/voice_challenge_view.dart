import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/services/speech_service.dart';
import '../../../adventures/domain/entities/challenge.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_input_view.dart';
import 'widgets/answer_status.dart';

/// Défi `voice` : dire la réponse à voix haute.
///
/// La reconnaissance passe par un [SpeechService] (un faux dans les tests).
/// Si le micro est refusé, ou pour les joueurs qui ne peuvent pas parler,
/// la réponse peut aussi être tapée.
class VoiceChallengeView extends StatefulWidget {
  const VoiceChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    this.speech,
  });

  final VoiceChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  /// `null` : la vraie reconnaissance vocale du téléphone.
  final SpeechService? speech;

  @override
  State<VoiceChallengeView> createState() => _VoiceChallengeViewState();
}

class _VoiceChallengeViewState extends State<VoiceChallengeView> {
  // Créé seulement au premier appui : aucun appel au micro à l'ouverture.
  late final SpeechService _speech = widget.speech ?? SpeechToTextService();

  AnswerStatus _status = AnswerStatus.pending;
  bool _listening = false;
  // Vrai pendant la demande du micro : un 2e appui rapide est ignoré.
  bool _starting = false;
  bool _typing = false;
  bool _micUnavailable = false;
  String _heard = '';
  String? _info;

  @override
  void dispose() {
    if (_listening) _speech.stop();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      _onDone();
      return;
    }

    if (_starting) return;
    _starting = true;
    try {
      await _startListening();
    } finally {
      _starting = false;
    }
  }

  Future<void> _startListening() async {
    final ready = await _speech.initialize();
    if (!mounted) return;
    if (!ready) {
      // Micro refusé ou absent : on passe à la saisie au clavier.
      setState(() {
        _micUnavailable = true;
        _typing = true;
      });
      return;
    }

    setState(() {
      _listening = true;
      _heard = '';
      _info = null;
    });
    await _speech.listen(
      locale: widget.challenge.locale,
      onResult: _onResult,
      onDone: _onDone,
    );
  }

  void _onResult(String text, {required bool isFinal}) {
    if (!mounted || _status != AnswerStatus.pending) return;
    setState(() => _heard = text);
    if (!isFinal) return;
    // Résultat final vide : rien entendu, ce n'est pas une erreur.
    if (text.trim().isEmpty) {
      _onDone();
    } else {
      _check(text);
    }
  }

  /// L'écoute s'est arrêtée sans résultat final.
  void _onDone() {
    if (!mounted || _status != AnswerStatus.pending) return;
    if (_heard.trim().isNotEmpty) {
      _check(_heard);
    } else {
      setState(() {
        _listening = false;
        _info = context.tr(
          "Je n'ai rien entendu. Appuie sur le micro et réessaie.",
        );
      });
    }
  }

  /// La vérification vient du domain (`VoiceChallenge.accepts`).
  void _check(String text) {
    final correct = widget.challenge.accepts(text);
    setState(() {
      _listening = false;
      _status = correct ? AnswerStatus.correct : AnswerStatus.wrong;
    });
    if (correct) {
      widget.onSolved();
    } else {
      widget.onFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_typing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_micUnavailable) const _MicUnavailableNote(),
          AnswerInputView(
            label: context.tr('Ta réponse'),
            accepts: widget.challenge.accepts,
            onSolved: widget.onSolved,
            onFailed: widget.onFailed,
          ),
        ],
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final answered = _status != AnswerStatus.pending;
    final message = _listening
        ? context.tr('Je t’écoute…')
        : (_info ?? context.tr('Appuie sur le micro et dis ta réponse.'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: _MicButton(
            listening: _listening,
            onPressed: answered ? null : _toggleListening,
          ),
        ),
        // Une fois la réponse donnée, la consigne n'a plus de sens.
        if (!answered) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (_heard.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '« $_heard »',
            style: textTheme.titleMedium?.copyWith(fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
        AnswerFeedback(status: _status),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: answered || _listening
              ? null
              : () => setState(() => _typing = true),
          icon: const Icon(Icons.keyboard),
          label: Text(context.tr('Taper la réponse')),
        ),
      ],
    );
  }
}

/// Gros bouton rond du micro. Pendant l'écoute, il change de couleur
/// (animation implicite) et devient un bouton « Arrêter ».
class _MicButton extends StatelessWidget {
  const _MicButton({required this.listening, required this.onPressed});

  final bool listening;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = listening ? colorScheme.error : colorScheme.primary;
    final foreground = listening ? colorScheme.onError : colorScheme.onPrimary;

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: listening ? context.tr('Arrêter l’écoute') : context.tr('Parler'),
      excludeSemantics: true,
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onPressed == null
              ? colorScheme.surfaceContainerHighest
              : background,
          boxShadow: [
            if (listening)
              BoxShadow(
                color: background.withValues(alpha: 0.4),
                blurRadius: 24,
                spreadRadius: 6,
              ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Icon(
              listening ? Icons.stop : Icons.mic,
              size: 40,
              color: onPressed == null
                  ? colorScheme.onSurfaceVariant
                  : foreground,
            ),
          ),
        ),
      ),
    );
  }
}

class _MicUnavailableNote extends StatelessWidget {
  const _MicUnavailableNote();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.mic_off, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.tr(
                'Micro indisponible ou refusé. Tu peux autoriser le micro '
                'dans les réglages du téléphone, ou taper ta réponse.',
              ),
              style: TextStyle(color: colorScheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
