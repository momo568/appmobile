import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../domain/entities/adventure.dart';

/// Tag commun aux deux `Hero` (liste et détail) d'une même aventure.
String adventureCoverHeroTag(String adventureId) =>
    'adventure-cover-$adventureId';

/// Image de couverture d'une aventure, dans un `Hero` :
/// en touchant une carte, l'image « vole » de la liste vers le détail.
///
/// On affiche la photo du site (dossier `assets/`). Si elle manque (nouvelle
/// aventure ajoutée seulement dans le JSON), on dessine à la place une
/// illustration de temples avec un `CustomPainter`.
class AdventureCover extends StatelessWidget {
  const AdventureCover({super.key, required this.adventure});

  final Adventure adventure;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: adventureCoverHeroTag(adventure.id),
      child: Semantics(
        image: true,
        label: context.tr('Photo : ruines antiques de {city}', {
          'city': adventure.city,
        }),
        child: Image.asset(
          'assets/${adventure.image}',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          excludeFromSemantics: true,
          // Photo absente ou illisible : illustration de secours.
          errorBuilder: (context, error, stackTrace) => CustomPaint(
            painter: RuinsPainter(CoverPalette.forId(adventure.id)),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

/// Couleurs d'une illustration.
final class CoverPalette {
  const CoverPalette({
    required this.skyTop,
    required this.skyBottom,
    required this.sun,
    required this.hills,
    required this.stone,
    required this.stoneShade,
    required this.ground,
    required this.tree,
  });

  final Color skyTop;
  final Color skyBottom;
  final Color sun;
  final Color hills;
  final Color stone;
  final Color stoneShade;
  final Color ground;
  final Color tree;

  /// Coucher de soleil (celle des maquettes).
  static const sunset = CoverPalette(
    skyTop: Color(0xFFF2A35E),
    skyBottom: Color(0xFFF8D59A),
    sun: Color(0xFFFCEFCB),
    hills: Color(0xFFE9BE84),
    stone: Color(0xFFEDC58F),
    stoneShade: Color(0xFFD49A5C),
    ground: Color(0xFFB77A43),
    tree: Color(0xFF5E8C3A),
  );

  /// Crépuscule bleu.
  static const dusk = CoverPalette(
    skyTop: Color(0xFF2E4F6B),
    skyBottom: Color(0xFF7FA0B8),
    sun: Color(0xFFE6EEF5),
    hills: Color(0xFF46708A),
    stone: Color(0xFFC9D4DE),
    stoneShade: Color(0xFF93A7B8),
    ground: Color(0xFF2B4558),
    tree: Color(0xFF41654A),
  );

  /// Terre de sienne.
  static const earth = CoverPalette(
    skyTop: Color(0xFF8A5A2E),
    skyBottom: Color(0xFFD3A266),
    sun: Color(0xFFF6DEAB),
    hills: Color(0xFFAE7A45),
    stone: Color(0xFFE6C597),
    stoneShade: Color(0xFFBF9663),
    ground: Color(0xFF6B4524),
    tree: Color(0xFF556B2F),
  );

  static const List<CoverPalette> all = [sunset, dusk, earth];

  /// Toujours la même palette pour une même aventure.
  static CoverPalette forId(String id) {
    final sum = id.codeUnits.fold<int>(0, (total, unit) => total + unit);
    return all[sum % all.length];
  }
}

/// Dessine le paysage : ciel, soleil, collines, trois temples et des arbres.
/// Toutes les positions sont relatives à la taille : le dessin s'adapte.
class RuinsPainter extends CustomPainter {
  const RuinsPainter(this.palette);

  final CoverPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.80;
    final paint = Paint()..isAntiAlias = true;

    // Ciel en dégradé.
    final sky = Offset.zero & size;
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [palette.skyTop, palette.skyBottom],
    ).createShader(sky);
    canvas.drawRect(sky, paint);
    paint.shader = null;

    // Soleil.
    paint.color = palette.sun;
    canvas.drawCircle(Offset(w * 0.80, h * 0.40), h * 0.17, paint);

    // Collines au loin.
    paint.color = palette.hills;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.68)
        ..quadraticBezierTo(w * 0.25, h * 0.56, w * 0.5, h * 0.66)
        ..quadraticBezierTo(w * 0.78, h * 0.76, w, h * 0.60)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      paint,
    );

    // Sol.
    paint.color = palette.ground;
    canvas.drawPath(
      Path()
        ..moveTo(0, horizon - h * 0.01)
        ..quadraticBezierTo(w * 0.5, horizon - h * 0.04, w, horizon + h * 0.02)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      paint,
    );

    // Les deux temples de côté, puis le grand temple devant,
    // posés sur le sol.
    final unit = h.clamp(0, w * 0.6).toDouble();
    final base = horizon + h * 0.02;
    _temple(canvas, paint, w * 0.27, base, unit * 0.52, unit * 0.40, 4);
    _temple(canvas, paint, w * 0.73, base, unit * 0.52, unit * 0.40, 4);
    _temple(
      canvas,
      paint,
      w * 0.50,
      base + h * 0.02,
      unit * 0.62,
      unit * 0.56,
      5,
    );

    // Arbres.
    _tree(canvas, paint, Offset(w * 0.12, horizon), h * 0.07);
    _tree(canvas, paint, Offset(w * 0.89, horizon + h * 0.01), h * 0.065);
  }

  /// Un temple : marches, colonnes, entablement et fronton triangulaire.
  void _temple(
    Canvas canvas,
    Paint paint,
    double cx,
    double baseY,
    double width,
    double height,
    int columnCount,
  ) {
    final stepHeight = height * 0.07;
    final columnsBottom = baseY - stepHeight;
    final columnsTop = columnsBottom - height * 0.60;
    final beamHeight = height * 0.10;
    final beamTop = columnsTop - beamHeight;

    // Fond sombre entre les colonnes.
    paint.color = palette.stoneShade.withValues(alpha: 0.55);
    canvas.drawRect(
      Rect.fromLTRB(
        cx - width * 0.42,
        columnsTop,
        cx + width * 0.42,
        columnsBottom,
      ),
      paint,
    );

    // Colonnes, avec une ombre sur le côté droit.
    final columnWidth = width * 0.09;
    final first = cx - width / 2 + width * 0.06;
    final gap = (width * 0.88 - columnWidth) / (columnCount - 1);
    for (var i = 0; i < columnCount; i++) {
      final x = first + i * gap;
      paint.color = palette.stone;
      canvas.drawRect(
        Rect.fromLTWH(x, columnsTop, columnWidth, columnsBottom - columnsTop),
        paint,
      );
      paint.color = palette.stoneShade;
      canvas.drawRect(
        Rect.fromLTWH(
          x + columnWidth * 0.62,
          columnsTop,
          columnWidth * 0.38,
          columnsBottom - columnsTop,
        ),
        paint,
      );
    }

    // Entablement (la poutre posée sur les colonnes).
    paint.color = palette.stone;
    canvas.drawRect(
      Rect.fromLTRB(cx - width / 2, beamTop, cx + width / 2, columnsTop),
      paint,
    );

    // Fronton.
    paint.color = palette.stoneShade;
    canvas.drawPath(
      Path()
        ..moveTo(cx - width * 0.54, beamTop)
        ..lineTo(cx, beamTop - height * 0.22)
        ..lineTo(cx + width * 0.54, beamTop)
        ..close(),
      paint,
    );

    // Marches.
    canvas.drawRect(
      Rect.fromLTRB(cx - width * 0.56, columnsBottom, cx + width * 0.56, baseY),
      paint,
    );
  }

  void _tree(Canvas canvas, Paint paint, Offset base, double radius) {
    paint.color = palette.ground.withValues(alpha: 0.9);
    canvas.drawRect(
      Rect.fromLTWH(
        base.dx - radius * 0.12,
        base.dy - radius * 1.4,
        radius * 0.24,
        radius * 1.4,
      ),
      paint,
    );
    paint.color = palette.tree;
    canvas.drawCircle(
      Offset(base.dx - radius * 0.5, base.dy - radius * 1.5),
      radius,
      paint,
    );
    canvas.drawCircle(
      Offset(base.dx + radius * 0.5, base.dy - radius * 1.9),
      radius * 0.85,
      paint,
    );
  }

  @override
  bool shouldRepaint(RuinsPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
