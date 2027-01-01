import 'package:flutter/material.dart';

import '../../../../../core/l10n/translations.dart';
import 'answer_status.dart';

/// Message sous un défi : « Bonne réponse ! » ou « Ce n'est pas ça ».
///
/// `liveRegion` : le lecteur d'écran (TalkBack) lit le message dès qu'il
/// apparaît, sans que l'utilisateur ait à le chercher.
class AnswerFeedback extends StatelessWidget {
  const AnswerFeedback({super.key, required this.status, this.wrongMessage});

  final AnswerStatus status;

  /// Message d'erreur plus précis (ex. « Trop court »). Par défaut :
  /// « Ce n'est pas ça… ».
  final String? wrongMessage;

  @override
  Widget build(BuildContext context) {
    final message = switch (status) {
      AnswerStatus.pending => null,
      AnswerStatus.correct => (
        Icons.celebration,
        context.tr('Bonne réponse !'),
      ),
      AnswerStatus.wrong => (
        Icons.close,
        wrongMessage ?? context.tr("Ce n'est pas ça…"),
      ),
    };
    final colors = status.colors(Theme.of(context).colorScheme);

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                liveRegion: true,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(message.$1, color: colors.foreground),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message.$2,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: colors.foreground),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
