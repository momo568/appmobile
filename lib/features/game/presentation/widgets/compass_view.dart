import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';

/// Boussole du jeu : la flèche orange montre la direction du lieu.
///
/// Animation **explicite** : un `AnimationController` fait tourner en
/// douceur le cadran et la flèche à chaque nouvelle mesure, par le plus
/// court chemin (de 350° à 10°, on tourne de 20°, pas de 340°).
///
/// - [heading] : direction du haut du téléphone (`null` sans boussole :
///   le nord reste en haut, comme sur une carte).
/// - [bearing] : direction du lieu (`null` sans position GPS : pas de
///   flèche).
class CompassView extends StatefulWidget {
  const CompassView({super.key, this.heading, this.bearing});

  final double? heading;
  final double? bearing;

  @override
  State<CompassView> createState() => _CompassViewState();
}

class _CompassViewState extends State<CompassView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  // Angles en degrés : du cadran (le « N » vers le vrai nord) et de la
  // flèche (vers le lieu), animés de leur ancienne à leur nouvelle valeur.
  late Tween<double> _dial = Tween(begin: _dialTarget, end: _dialTarget);
  late Tween<double> _arrow = Tween(begin: _arrowTarget, end: _arrowTarget);

  static const _cardinals = ['N', 'E', 'S', 'O'];

  double get _dialTarget => -(widget.heading ?? 0);
  double get _arrowTarget => (widget.bearing ?? 0) - (widget.heading ?? 0);

  @override
  void didUpdateWidget(CompassView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.heading == widget.heading &&
        oldWidget.bearing == widget.bearing) {
      return;
    }
    // On repart de l'angle affiché en ce moment, vers le nouvel angle.
    final dialNow = _dial.evaluate(_controller);
    final arrowNow = _arrow.evaluate(_controller);
    _dial = Tween(begin: dialNow, end: _closest(dialNow, _dialTarget));
    _arrow = Tween(begin: arrowNow, end: _closest(arrowNow, _arrowTarget));
    _controller.forward(from: 0);
  }

  /// L'angle équivalent à [target] le plus proche de [from] (± 180°).
  static double _closest(double from, double target) {
    final delta = ((target - from) % 360 + 540) % 360 - 180;
    return from + delta;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasArrow = widget.bearing != null;
    final cardinals = [for (final letter in _cardinals) context.tr(letter)];
    return AspectRatio(
      aspectRatio: 1,
      // AnimatedBuilder : seul le dessin est refait à chaque image.
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _CompassPainter(
            dialDegrees: _dial.evaluate(_controller),
            arrowDegrees: hasArrow ? _arrow.evaluate(_controller) : null,
            ring: colorScheme.outlineVariant,
            face: colorScheme.surfaceContainerLowest,
            north: colorScheme.primary,
            letters: colorScheme.onSurfaceVariant,
            centre: colorScheme.primary,
            cardinals: cardinals,
          ),
        ),
      ),
    );
  }
}

/// Dessin de la boussole : cadran, lettres N / E / S / O et flèche.
class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.dialDegrees,
    required this.arrowDegrees,
    required this.ring,
    required this.face,
    required this.north,
    required this.letters,
    required this.centre,
    required this.cardinals,
  });

  final double dialDegrees;
  final double? arrowDegrees;
  final Color ring;
  final Color face;
  final Color north;
  final Color letters;
  final Color centre;

  /// Nord, est, sud, ouest : « N E S O » en français.
  final List<String> cardinals;

  static const _arrowStart = Color(0xFFF08A3C);
  static const _arrowEnd = Color(0xFFE4572E);
  static const _tail = Color(0xFFBFC9C3);

  static double _radians(double degrees) => degrees * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    // Fond et cercle du cadran.
    canvas.drawCircle(center, radius, Paint()..color = face);
    canvas.drawCircle(
      center,
      radius - 1.5,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Lettres : le cadran tourne pour que « N » montre le vrai nord.
    for (var index = 0; index < 4; index++) {
      final angle = _radians(dialDegrees + index * 90);
      final position =
          center + Offset(math.sin(angle), -math.cos(angle)) * (radius * 0.78);
      final painter = TextPainter(
        text: TextSpan(
          text: cardinals[index],
          style: TextStyle(
            color: index == 0 ? north : letters,
            fontSize: radius * 0.14,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        position - Offset(painter.width / 2, painter.height / 2),
      );
    }

    final arrow = arrowDegrees;
    if (arrow != null) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(_radians(arrow));
      final length = radius * 0.6;
      final width = radius * 0.16;
      // Queue grise, puis pointe orange (en dégradé) vers le lieu.
      canvas.drawPath(
        Path()
          ..moveTo(-width, 0)
          ..lineTo(0, length * 0.8)
          ..lineTo(width, 0)
          ..close(),
        Paint()..color = _tail,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-width, 0)
          ..lineTo(0, -length)
          ..lineTo(width, 0)
          ..close(),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_arrowStart, _arrowEnd],
          ).createShader(Rect.fromLTRB(-width, -length, width, 0)),
      );
      canvas.restore();
    }

    // Centre : rond blanc cerclé de vert.
    canvas.drawCircle(center, radius * 0.08, Paint()..color = face);
    canvas.drawCircle(
      center,
      radius * 0.08,
      Paint()
        ..color = centre
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.035,
    );
  }

  @override
  bool shouldRepaint(_CompassPainter oldDelegate) =>
      oldDelegate.dialDegrees != dialDegrees ||
      oldDelegate.arrowDegrees != arrowDegrees ||
      oldDelegate.face != face ||
      !listEquals(oldDelegate.cardinals, cardinals);
}
