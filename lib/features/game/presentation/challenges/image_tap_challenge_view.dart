import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../domain/image_tap_rules.dart';
import 'widgets/answer_feedback.dart';
import 'widgets/answer_status.dart';

/// Défi `imageTap` : toucher la bonne zone d'une photo.
///
/// La consigne (« touche le temple de Jupiter ») est dans l'énigme,
/// affichée au-dessus par l'écran du défi.
///
/// Le toucher est converti en valeurs **relatives** (de 0 à 1), puis la
/// règle du domain ([ImageTapChallengeRules.accepts]) dit s'il est dans
/// le cercle cible. Après un toucher, la photo est bloquée.
class ImageTapChallengeView extends StatefulWidget {
  const ImageTapChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
  });

  final ImageTapChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  /// Les photos des aventures sont au format 3:2 (paysage).
  static const double imageAspectRatio = 3 / 2;

  /// Clé de la zone à toucher (pour les tests).
  static const Key imageKey = ValueKey('image-tap-zone');

  @override
  State<ImageTapChallengeView> createState() => _ImageTapChallengeViewState();
}

class _ImageTapChallengeViewState extends State<ImageTapChallengeView> {
  /// Point touché, en valeurs relatives (`null` : pas encore touché).
  Offset? _tap;
  AnswerStatus _status = AnswerStatus.pending;

  void _onTap(Offset position, Size size) {
    if (_tap != null || size.isEmpty) return;
    final x = position.dx / size.width;
    final y = position.dy / size.height;
    final correct = widget.challenge.accepts(x, y);
    setState(() {
      _tap = Offset(x, y);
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
    final scheme = Theme.of(context).colorScheme;
    final tap = _tap;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('Touche la photo au bon endroit.'),
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: ImageTapChallengeView.imageAspectRatio,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                return Semantics(
                  label: context.tr(
                    'Photo à toucher : touche la zone qui répond '
                    'à l’énigme',
                  ),
                  image: true,
                  child: GestureDetector(
                    key: ImageTapChallengeView.imageKey,
                    // Toute la photo réagit : bien plus grand que 48 dp.
                    behavior: HitTestBehavior.opaque,
                    onTapUp: tap == null
                        ? (details) => _onTap(details.localPosition, size)
                        : null,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/${widget.challenge.image}',
                          // `fill` : les valeurs relatives de la cible
                          // correspondent à toute la surface affichée.
                          fit: BoxFit.fill,
                          excludeFromSemantics: true,
                          errorBuilder: (context, error, stackTrace) =>
                              ColoredBox(
                                color: scheme.primaryContainer,
                                child: const Icon(
                                  Icons.account_balance,
                                  size: 64,
                                ),
                              ),
                        ),
                        if (tap != null)
                          Positioned(
                            left: tap.dx * size.width - 24,
                            top: tap.dy * size.height - 24,
                            child: _TapMarker(status: _status),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        AnswerFeedback(status: _status),
      ],
    );
  }
}

/// Rond posé là où le joueur a touché : vert si juste, rouge sinon.
///
/// Animation **implicite** : le rond grossit en apparaissant.
class _TapMarker extends StatelessWidget {
  const _TapMarker({required this.status});

  final AnswerStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final correct = status == AnswerStatus.correct;
    final color = correct ? scheme.primary : scheme.error;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          // Bord blanc : le rond reste visible sur une photo sombre.
          border: Border.all(color: Colors.white, width: 3),
        ),
        // Icône en plus de la couleur (lisible sans distinguer les couleurs).
        child: Icon(
          correct ? Icons.check : Icons.close,
          color: correct ? scheme.onPrimary : scheme.onError,
          semanticLabel: correct
              ? context.tr('Bonne zone')
              : context.tr('Mauvaise zone'),
        ),
      ),
    );
  }
}
