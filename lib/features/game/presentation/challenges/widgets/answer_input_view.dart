import 'package:flutter/material.dart';

import '../../../../../core/l10n/translations.dart';
import 'answer_feedback.dart';
import 'answer_status.dart';

/// Champ de réponse + bouton « Valider », partagé par les défis où l'on tape
/// la réponse : `text`, `anagram`, `code` et la saisie manuelle du `qr`.
///
/// La vérification ([accepts]) vient du domain : ce widget ne sait pas
/// quelle est la bonne réponse.
class AnswerInputView extends StatefulWidget {
  const AnswerInputView({
    super.key,
    required this.label,
    required this.accepts,
    required this.onSolved,
    required this.onFailed,
    this.hint,
    this.capitalization = TextCapitalization.none,
  });

  /// Libellé du champ (« Ta réponse », « Code du trésor »…).
  final String label;
  final String? hint;
  final bool Function(String input) accepts;
  final VoidCallback onSolved;
  final VoidCallback onFailed;
  final TextCapitalization capitalization;

  @override
  State<AnswerInputView> createState() => _AnswerInputViewState();
}

class _AnswerInputViewState extends State<AnswerInputView> {
  final _controller = TextEditingController();
  AnswerStatus _status = AnswerStatus.pending;

  @override
  void initState() {
    super.initState();
    // Réactive le bouton « Valider » dès qu'il y a du texte.
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _status == AnswerStatus.pending && _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    final correct = widget.accepts(_controller.text);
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
    final scheme = Theme.of(context).colorScheme;
    final colors = _status.colors(scheme);
    final answered = _status != AnswerStatus.pending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          enabled: !answered,
          // Un champ désactivé est gris : on garde la réponse bien lisible.
          style: answered ? TextStyle(color: colors.foreground) : null,
          autocorrect: false,
          textCapitalization: widget.capitalization,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            floatingLabelStyle: answered
                ? TextStyle(color: colors.foreground)
                : null,
            filled: true,
            fillColor: colors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            // Bordure verte ou rouge une fois la réponse donnée.
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.border, width: 2.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _canSubmit ? _submit : null,
          icon: const Icon(Icons.check),
          label: Text(context.tr('Valider')),
        ),
        AnswerFeedback(status: _status),
      ],
    );
  }
}
