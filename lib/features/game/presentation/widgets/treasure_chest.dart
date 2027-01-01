import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';

/// Coffre au trésor qui s'ouvre tout seul à l'arrivée sur l'écran.
///
/// **Animation explicite** : un `AnimationController` pilote trois étapes
/// (`Interval`) sur 1,8 s :
/// 1. le coffre apparaît en grossissant (petit rebond) ;
/// 2. le couvercle s'ouvre et les pièces d'or montent ;
/// 3. une lueur dorée s'allume derrière.
///
/// Si l'utilisateur a demandé moins d'animations (accessibilité), le coffre
/// est affiché directement ouvert.
class TreasureChest extends StatefulWidget {
  const TreasureChest({super.key, this.size = 220});

  /// Largeur du coffre (la hauteur suit : 90 % de la largeur).
  final double size;

  @override
  State<TreasureChest> createState() => _TreasureChestState();
}

class _TreasureChestState extends State<TreasureChest>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  // Chaque étape occupe une partie (Interval) de la durée totale.
  late final Animation<double> _pop = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.35, curve: Curves.easeOutBack),
  );
  late final Animation<double> _lid = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _glow = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.55, 1, curve: Curves.easeOut),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery n'est lisible qu'ici (pas dans initState).
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = context.kenzColors.gold;
    return Semantics(
      image: true,
      label: context.tr('Coffre au trésor ouvert, rempli de pièces d’or'),
      child: SizedBox(
        width: widget.size,
        height: widget.size * 0.9,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Transform.scale(
            scale: 0.6 + 0.4 * _pop.value,
            child: CustomPaint(
              painter: ChestPainter(
                lid: _lid.value,
                glow: _glow.value,
                gold: gold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dessine le coffre. [lid] et [glow] vont de 0 (fermé, éteint) à 1.
class ChestPainter extends CustomPainter {
  const ChestPainter({
    required this.lid,
    required this.glow,
    required this.gold,
  });

  final double lid;
  final double glow;
  final Color gold;

  static const Color _wood = Color(0xFF9A5B2A);
  static const Color _darkWood = Color(0xFF5E3214);
  static const Color _goldDark = Color(0xFF9A6A0C);
  static const Color _keyhole = Color(0xFF5A3D00);

  @override
  void paint(Canvas canvas, Size size) {
    // On dessine dans une grille de 220 × 200, mise à l'échelle.
    canvas.scale(size.width / 220, size.height / 200);

    _paintGlow(canvas);
    _paintLid(canvas);
    _paintBody(canvas);
    // Les pièces débordent du coffre : dessinées en dernier, devant.
    _paintCoins(canvas);
  }

  void _paintGlow(Canvas canvas) {
    if (glow <= 0) return;
    const center = Offset(110, 110);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          gold.withValues(alpha: 0.5 * glow),
          gold.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 110));
    canvas.drawCircle(center, 110, paint);
  }

  /// Couvercle : sa charnière est en bas (y = 100). En s'ouvrant, il
  /// devient plus haut et plus étroit en haut (effet de perspective).
  void _paintLid(Canvas canvas) {
    final height = lerpDouble(36, 80, lid) ?? 36;
    final inset = lerpDouble(0, 18, lid) ?? 0;
    final top = 100 - height;
    final path = Path()
      ..moveTo(40, 100)
      ..lineTo(40 + inset, top + 12)
      ..quadraticBezierTo(110, top - 8, 180 - inset, top + 12)
      ..lineTo(180, 100)
      ..close();

    // Ouvert, on voit l'intérieur du couvercle : bois plus sombre.
    canvas.drawPath(
      path,
      Paint()..color = Color.lerp(_wood, _darkWood, lid) ?? _wood,
    );

    // Bande dorée verticale au milieu du couvercle.
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      Rect.fromLTWH(104, top - 10, 12, height + 10),
      Paint()..color = gold,
    );
    canvas.restore();

    // Bord doré du couvercle.
    canvas.drawPath(
      path,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Pièces d'or : elles montent quand le couvercle est à moitié ouvert.
  void _paintCoins(Canvas canvas) {
    final shown = ((lid - 0.4) / 0.6).clamp(0.0, 1.0);
    if (shown == 0) return;
    final rise = (1 - shown) * 12;
    final fill = Paint()..color = gold.withValues(alpha: shown);
    final edge = Paint()
      ..color = _goldDark.withValues(alpha: shown)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // Deux rangées : trois pièces devant, deux derrière.
    const coins = [
      Offset(96, 88),
      Offset(124, 88),
      Offset(80, 97),
      Offset(110, 98),
      Offset(140, 97),
    ];
    for (final position in coins) {
      final coin = Rect.fromCenter(
        center: position.translate(0, rise),
        width: 34,
        height: 14,
      );
      canvas
        ..drawOval(coin, fill)
        ..drawOval(coin, edge);
    }
  }

  void _paintBody(Canvas canvas) {
    final goldPaint = Paint()..color = gold;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(40, 100, 140, 84),
          const Radius.circular(10),
        ),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_wood, _darkWood],
          ).createShader(const Rect.fromLTWH(40, 100, 140, 84)),
      )
      // Bandes dorées.
      ..drawRect(const Rect.fromLTWH(40, 100, 140, 14), goldPaint)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(40, 170, 140, 14),
          const Radius.circular(4),
        ),
        goldPaint,
      )
      ..drawRect(const Rect.fromLTWH(62, 100, 12, 84), goldPaint)
      ..drawRect(const Rect.fromLTWH(146, 100, 12, 84), goldPaint);

    // Serrure.
    final lock = RRect.fromRectAndRadius(
      const Rect.fromLTWH(96, 118, 28, 34),
      const Radius.circular(6),
    );
    canvas
      ..drawRRect(lock, goldPaint)
      ..drawRRect(
        lock,
        Paint()
          ..color = _goldDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(const Offset(110, 132), 5, Paint()..color = _keyhole)
      ..drawRect(
        const Rect.fromLTWH(108, 134, 4, 10),
        Paint()..color = _keyhole,
      );
  }

  @override
  bool shouldRepaint(ChestPainter oldDelegate) =>
      oldDelegate.lid != lid ||
      oldDelegate.glow != glow ||
      oldDelegate.gold != gold;
}
