import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../adventures/domain/entities/challenge.dart';
import 'qr_scanner_screen.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_input_view.dart';
import 'widgets/answer_status.dart';

/// Fonction qui lit un QR code et renvoie son texte (`null` si annulé).
/// Les tests et le mode démo en passent une fausse, sans caméra.
typedef QrScan = Future<String?> Function(BuildContext context);

/// Défi `qr` : scanner le code Kenz affiché sur le lieu.
///
/// Si la caméra ne marche pas (émulateur, permission refusée, code abîmé),
/// le joueur peut taper le code écrit sous le QR code.
class QrChallengeView extends StatefulWidget {
  const QrChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    this.scan = openQrScanner,
  });

  final QrChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;
  final QrScan scan;

  @override
  State<QrChallengeView> createState() => _QrChallengeViewState();
}

class _QrChallengeViewState extends State<QrChallengeView> {
  AnswerStatus _status = AnswerStatus.pending;
  bool _manualEntry = false;

  Future<void> _scan() async {
    final scanned = await widget.scan(context);
    // Écran quitté pendant le scan, ou scan annulé : on ne fait rien.
    if (!mounted || scanned == null) return;

    final correct = widget.challenge.accepts(scanned);
    setState(
      () => _status = correct ? AnswerStatus.correct : AnswerStatus.wrong,
    );
    if (correct) {
      widget.onSolved();
    } else {
      widget.onFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_manualEntry) {
      return AnswerInputView(
        label: context.tr('Code écrit sous le QR code'),
        hint: context.translations.leftToRight('KENZ-…'),
        capitalization: TextCapitalization.characters,
        accepts: widget.challenge.acceptsTyped,
        onSolved: widget.onSolved,
        onFailed: widget.onFailed,
      );
    }

    final answered = _status != AnswerStatus.pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: answered ? null : _scan,
          icon: const Icon(Icons.qr_code_scanner),
          label: Text(context.tr('Scanner le QR code')),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: answered
              ? null
              : () => setState(() => _manualEntry = true),
          icon: const Icon(Icons.keyboard),
          label: Text(context.tr('Taper le code à la main')),
        ),
        AnswerFeedback(status: _status),
      ],
    );
  }
}
