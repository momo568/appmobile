import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/services/compass_service.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../domain/compass_hold.dart';
import '../widgets/compass_view.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_status.dart';

/// Défi `compass` : garder le téléphone tourné vers un cap
/// (`targetHeading ± tolerance`) pendant `holdSeconds` secondes.
///
/// La boussole passe par l'interface [CompassService] (une fausse dans
/// les tests). Le chronomètre est la classe [CompassHold] du domain.
///
/// Ce défi ne peut pas être raté : le joueur tourne jusqu'à trouver le
/// bon cap. `onFailed` n'est donc jamais appelé.
class CompassChallengeView extends StatefulWidget {
  const CompassChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    required this.compass,
    this.clock = DateTime.now,
  });

  final CompassChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;
  final CompassService compass;

  /// L'heure actuelle : une fausse horloge dans les tests.
  final DateTime Function() clock;

  /// Sans mesure pendant ce temps, on propose de tourner le cadran à la main.
  static const Duration noCompassDelay = Duration(seconds: 3);

  @override
  State<CompassChallengeView> createState() => _CompassChallengeViewState();
}

class _CompassChallengeViewState extends State<CompassChallengeView> {
  late final CompassHold _hold = CompassHold(widget.challenge);
  StreamSubscription<double>? _headings;

  /// Vérifie le chronomètre 10 fois par seconde tant que le cap est bon.
  Timer? _ticker;
  Timer? _noCompassTimer;

  double? _heading;
  double _progress = 0;
  bool _solved = false;

  /// Vrai si le téléphone n'a pas de boussole (émulateur).
  bool _manual = false;

  @override
  void initState() {
    super.initState();
    _headings = widget.compass.headings().listen(
      _onHeading,
      onError: (Object _) => _showManualDial(),
    );
    _noCompassTimer = Timer(CompassChallengeView.noCompassDelay, () {
      if (_heading == null) _showManualDial();
    });
  }

  @override
  void dispose() {
    _headings?.cancel();
    _ticker?.cancel();
    _noCompassTimer?.cancel();
    super.dispose();
  }

  void _showManualDial() {
    if (!mounted || _solved) return;
    setState(() => _manual = true);
  }

  /// Nouvelle mesure (de la boussole, ou du cadran manuel).
  void _onHeading(double heading) {
    if (!mounted || _solved) return;
    _hold.update(heading, widget.clock());
    setState(() => _heading = heading);

    if (_hold.isOnTarget) {
      _ticker ??= Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => _checkHold(),
      );
      _checkHold();
    } else {
      _ticker?.cancel();
      _ticker = null;
      setState(() => _progress = 0);
    }
  }

  void _checkHold() {
    if (!mounted || _solved) return;
    final now = widget.clock();
    setState(() => _progress = _hold.progress(now));
    if (!_hold.isComplete(now)) return;

    // Cap tenu assez longtemps : défi réussi (une seule fois).
    _ticker?.cancel();
    _ticker = null;
    _headings?.cancel();
    setState(() => _solved = true);
    widget.onSolved();
  }

  @override
  Widget build(BuildContext context) {
    final challenge = widget.challenge;
    final textTheme = Theme.of(context).textTheme;
    final heading = _heading;
    final target = CompassPoint.fromBearing(challenge.targetHeading).label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          challenge.instruction,
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            // La flèche montre le cap visé, par rapport au haut du téléphone.
            child: Semantics(
              label: heading == null
                  ? context.tr('Boussole : en attente de mesure')
                  : context.tr(
                      'Boussole : tu vises {heading} degrés, il faut viser {target}',
                      {
                        'heading': heading.round(),
                        'target': context.tr(_the(target)),
                      },
                    ),
              child: ExcludeSemantics(
                child: CompassView(
                  heading: heading,
                  bearing: challenge.targetHeading,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(
            _statusText(heading, target),
            style: textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _progress,
            minHeight: 10,
            semanticsLabel: context.tr('Temps tenu sur le bon cap'),
            semanticsValue: '${(_progress * 100).round()} %',
          ),
        ),
        if (_manual && !_solved) ...[
          const SizedBox(height: 16),
          Text(
            context.tr(
              'Aucune boussole détectée sur ce téléphone : '
              'tourne le cadran à la main.',
            ),
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          Slider(
            value: heading ?? 180,
            max: 360,
            divisions: 360,
            label: '${(heading ?? 180).round()}°',
            semanticFormatterCallback: (value) =>
                context.tr('{n} degrés', {'n': value.round()}),
            onChanged: _onHeading,
          ),
        ],
        AnswerFeedback(
          status: _solved ? AnswerStatus.correct : AnswerStatus.pending,
        ),
      ],
    );
  }

  String _statusText(double? heading, String target) {
    if (_solved) return context.tr('Cap tenu !');
    if (heading == null) return context.tr('Tourne doucement ton téléphone…');
    if (_hold.isOnTarget) {
      return context.tr('C’est le bon cap, ne bouge plus ({n} s)…', {
        'n': widget.challenge.holdSeconds,
      });
    }
    final now = CompassPoint.fromBearing(heading).label;
    return context.tr('Tu vises {now} ({heading}°). Vise {target}.', {
      'now': context.tr(_the(now)),
      'heading': heading.round(),
      'target': context.tr(_the(target)),
    });
  }

  /// « le nord », mais « l’est » et « l’ouest ».
  static String _the(String direction) =>
      direction.startsWith(RegExp('[aeiou]'))
      ? 'l’$direction'
      : 'le $direction';
}
