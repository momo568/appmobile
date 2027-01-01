import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/french_format.dart';
import '../../domain/certificate.dart';

/// Le certificat d'explorateur, dessiné comme un vrai diplôme A4 en paysage.
///
/// Sa taille est fixe ([size]) : l'écran le réduit avec un `FittedBox`, et le
/// PDF utilise exactement le même dessin.
class CertificatePaper extends StatelessWidget {
  const CertificatePaper({
    super.key,
    required this.certificate,
    required this.playerName,
  });

  /// Une page A4 en paysage (297 × 210 mm) à 96 points par pouce.
  static const Size size = Size(1123, 794);

  final Certificate certificate;
  final String playerName;

  // Couleurs fixes : un papier crème, même si l'application est en sombre.
  static const Color cream = Color(0xFFFFF9EC);
  static const Color ink = Color(0xFF3B2A08);
  static const Color inkSoft = Color(0xFF6E5524);
  static const Color gold = Color(0xFFC8921A);
  static const Color green = Color(0xFF0B5442);

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      // La taille du texte réglée sur le téléphone ne change pas le diplôme.
      child: ColoredBox(
        color: cream,
        child: SizedBox.fromSize(
          size: size,
          child: CustomPaint(
            painter: const _FramePainter(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(72, 56, 72, 52),
              child: Column(
                children: [
                  // `scaleDown` : si un texte est très long (nom, titre),
                  // tout le contenu rétrécit au lieu de déborder.
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: size.width - 144,
                          child: _Body(
                            certificate: certificate,
                            playerName: playerName,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _Footer(certificate: certificate),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Style des textes du diplôme. La hauteur de ligne est fixée pour que
  /// l'arabe et le français prennent la même place.
  static TextStyle text(
    double fontSize, {
    Color color = ink,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: 'serif',
    fontSize: fontSize,
    height: 1.3,
    color: color,
    fontWeight: weight,
    letterSpacing: letterSpacing,
  );
}

/// Titre, nom du joueur, aventure, code et résultats.
class _Body extends StatelessWidget {
  const _Body({required this.certificate, required this.playerName});

  final Certificate certificate;
  final String playerName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'KENZ',
          style: CertificatePaper.text(
            26,
            color: CertificatePaper.green,
            weight: FontWeight.w700,
            letterSpacing: 10,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          context.tr('CERTIFICAT D’EXPLORATEUR'),
          textAlign: TextAlign.center,
          style: CertificatePaper.text(
            50,
            color: CertificatePaper.green,
            weight: FontWeight.w700,
            letterSpacing: context.capsSpacing(3),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          context.tr('décerné à'),
          style: CertificatePaper.text(24, color: CertificatePaper.inkSoft),
        ),
        const SizedBox(height: 6),
        // Une seule ligne : un nom très long rétrécit.
        SizedBox(
          height: 80,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              playerName.isEmpty ? '. . . . . . . . . . . .' : playerName,
              maxLines: 1,
              style: CertificatePaper.text(58, weight: FontWeight.w700),
            ),
          ),
        ),
        Container(width: 560, height: 2.5, color: CertificatePaper.gold),
        const SizedBox(height: 18),
        Text(
          context.tr('pour avoir trouvé le trésor de « {title} »', {
            'title': certificate.adventureTitle,
          }),
          textAlign: TextAlign.center,
          style: CertificatePaper.text(27),
        ),
        const SizedBox(height: 20),
        _Code(certificate.code),
        const SizedBox(height: 22),
        Row(
          children: [
            _Fact(
              label: context.tr('Score'),
              value: context.tr('{n} points', {
                'n': FrenchFormat.number(certificate.score),
              }),
            ),
            _Fact(
              label: context.tr('Temps'),
              value: context.duration(certificate.duration),
            ),
            _Fact(
              label: context.tr('Étapes'),
              value: '${certificate.steps}/${certificate.steps}',
            ),
          ],
        ),
      ],
    );
  }
}

/// Le code secret en tuiles dorées, toujours de gauche à droite.
class _Code extends StatelessWidget {
  const _Code(this.code);

  final String code;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.ltr,
      children: [
        for (final letter in code.split(''))
          Container(
            width: 50,
            height: 58,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFBE7B6),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: CertificatePaper.gold, width: 2),
            ),
            child: Text(
              letter,
              style: CertificatePaper.text(30, weight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

/// « Score / 1 380 points » : un petit titre et sa valeur.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: CertificatePaper.text(19, color: CertificatePaper.inkSoft),
          ),
          Text(
            value,
            style: CertificatePaper.text(28, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Bas de page : date et numéro, sceau doré, signature.
class _Footer extends StatelessWidget {
  const _Footer({required this.certificate});

  final Certificate certificate;

  @override
  Widget build(BuildContext context) {
    final small = CertificatePaper.text(19, color: CertificatePaper.inkSoft);
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    context.tr('Délivré le {date}', {
                      'date': context.date(certificate.date),
                    }),
                    style: small,
                  ),
                  Text(
                    context.tr('N° {number}', {'number': certificate.number}),
                    style: small,
                  ),
                ],
              ),
            ),
            const _Seal(),
            Expanded(
              child: Column(
                children: [
                  Text(
                    context.tr('L’équipe Kenz'),
                    style: CertificatePaper.text(
                      26,
                      color: CertificatePaper.green,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Container(
                    width: 220,
                    height: 1.5,
                    color: CertificatePaper.inkSoft,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Honnête : c'est un souvenir de jeu, pas un vrai diplôme d'État.
        Text(
          context.tr('Certificat de jeu, sans valeur officielle'),
          style: CertificatePaper.text(15, color: CertificatePaper.inkSoft),
        ),
      ],
    );
  }
}

/// Le sceau : une médaille dorée.
class _Seal extends StatelessWidget {
  const _Seal();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: CertificatePaper.gold,
        border: Border.all(color: const Color(0xFFFBE7B6), width: 7),
        boxShadow: const [
          BoxShadow(color: CertificatePaper.gold, spreadRadius: 3),
        ],
      ),
      child: const Icon(
        Icons.workspace_premium,
        size: 62,
        color: CertificatePaper.cream,
      ),
    );
  }
}

/// Le cadre doré et, très clairs dans le fond, les trois temples du
/// Capitole de Sufetula.
class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final temple = Paint()
      ..color = CertificatePaper.gold.withValues(alpha: 0.10);
    for (final center in const [0.24, 0.5, 0.76]) {
      _paintTemple(canvas, size, size.width * center, temple);
    }

    final page = Offset.zero & size;
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas.drawRect(page.deflate(24), line(CertificatePaper.green, 8));
    canvas.drawRect(page.deflate(36), line(CertificatePaper.gold, 2.5));

    // Un losange doré dans chaque coin du cadre.
    final corner = Paint()..color = CertificatePaper.gold;
    final inner = page.deflate(36);
    for (final point in [
      inner.topLeft,
      inner.topRight,
      inner.bottomLeft,
      inner.bottomRight,
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(point.dx, point.dy - 15)
          ..lineTo(point.dx + 15, point.dy)
          ..lineTo(point.dx, point.dy + 15)
          ..lineTo(point.dx - 15, point.dy)
          ..close(),
        corner,
      );
    }
  }

  /// Un temple : fronton, architrave, quatre colonnes et marches.
  void _paintTemple(Canvas canvas, Size size, double cx, Paint paint) {
    const half = 120.0;
    final top = size.height * 0.34;
    final bottom = size.height * 0.80;
    canvas.drawPath(
      Path()
        ..moveTo(cx - half, top)
        ..lineTo(cx, top - 70)
        ..lineTo(cx + half, top)
        ..close(),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTRB(cx - half, top + 6, cx + half, top + 26),
      paint,
    );
    for (var column = 0; column < 4; column++) {
      final x = cx - 92 + column * (184 / 3);
      canvas.drawRect(Rect.fromLTRB(x - 13, top + 32, x + 13, bottom), paint);
    }
    canvas.drawRect(
      Rect.fromLTRB(cx - half - 12, bottom + 6, cx + half + 12, bottom + 24),
      paint,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}
