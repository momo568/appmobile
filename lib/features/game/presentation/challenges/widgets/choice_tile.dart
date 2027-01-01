import 'package:flutter/material.dart';

import '../../../../../core/l10n/translations.dart';
import 'answer_status.dart';

/// Une réponse à toucher (quiz, vrai / faux).
///
/// Animation **implicite** : quand [status] change, `AnimatedContainer`
/// passe tout seul du blanc au vert (juste) ou au rouge (faux).
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.badge,
    required this.label,
    required this.status,
    required this.onTap,
  });

  /// Pastille à gauche : une lettre (« A ») ou une icône.
  final Widget badge;
  final String label;
  final AnswerStatus status;

  /// `null` quand on ne peut plus répondre : la tuile est désactivée.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = status.colors(scheme);

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: status != AnswerStatus.pending,
      label: switch (status) {
        AnswerStatus.pending => label,
        AnswerStatus.correct => context.tr('{label}, bonne réponse', {
          'label': label,
        }),
        AnswerStatus.wrong => context.tr('{label}, mauvaise réponse', {
          'label': label,
        }),
      },
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colors.border,
            width: status == AnswerStatus.pending ? 1.5 : 2.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  _Badge(status: status, child: badge),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Icône en plus de la couleur : lisible aussi pour les
                  // personnes qui distinguent mal le vert et le rouge.
                  switch (status) {
                    AnswerStatus.pending => const SizedBox(width: 28),
                    AnswerStatus.correct => Icon(
                      Icons.check_circle,
                      color: scheme.primary,
                      size: 28,
                    ),
                    AnswerStatus.wrong => Icon(
                      Icons.cancel,
                      color: scheme.error,
                      size: 28,
                    ),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Carré arrondi de la lettre « A », « B »… (plein quand la réponse est donnée).
class _Badge extends StatelessWidget {
  const _Badge({required this.status, required this.child});

  final AnswerStatus status;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      AnswerStatus.pending => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
      AnswerStatus.correct => (scheme.primary, scheme.onPrimary),
      AnswerStatus.wrong => (scheme.error, scheme.onError),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: foreground),
        child: DefaultTextStyle.merge(
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
          child: child,
        ),
      ),
    );
  }
}
