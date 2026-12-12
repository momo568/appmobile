import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/kenz_colors.dart';
import '../../../../core/utils/french_format.dart';
import '../../domain/certificate.dart';
import '../../domain/game_result.dart';
import '../widgets/treasure_chest.dart';

/// Ouvre le menu de partage du téléphone. Remplaçable dans les tests.
typedef ShareCertificate = Future<void> Function(Certificate certificate);

/// Partage réel : le menu Android (WhatsApp, Messenger, e-mail...).
Future<void> shareWithSystem(Certificate certificate) async {
  await SharePlus.instance.share(
    ShareParams(
      text: certificate.shareText,
      subject: 'Mon certificat d’explorateur Kenz',
    ),
  );
}

/// Écran de fin d'aventure (route `/play/:id/treasure`, maquette
/// `tresor.png`) : coffre qui s'ouvre, code secret, score, temps et
/// certificat d'explorateur.
class TreasureScreen extends StatelessWidget {
  const TreasureScreen({
    super.key,
    required this.result,
    this.share = shareWithSystem,
  });

  /// `null` si on arrive ici sans résultat (par exemple par un lien direct).
  final GameResult? result;

  /// Partage du certificat (un faux dans les tests).
  final ShareCertificate share;

  // Fond vert profond de la maquette : texte blanc toujours lisible,
  // en thème clair comme en thème sombre.
  static const List<Color> _background = [
    Color(0xFF17876A),
    Color(0xFF0B5442),
    Color(0xFF05281F),
  ];

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    // Bouton retour d'Android : le trésor est la fin du jeu, on revient
    // aux aventures (et pas à l'écran de jeu, ni hors de l'application).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.adventures);
      },
      child: _buildScaffold(context, result),
    );
  }

  Widget _buildScaffold(BuildContext context, GameResult? result) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 1.3,
            colors: _background,
          ),
        ),
        child: SafeArea(
          child: Theme(
            // Sur ce fond sombre, textes et icônes en blanc.
            data: Theme.of(context).copyWith(
              textTheme: Theme.of(context).textTheme
                  .apply(bodyColor: Colors.white, displayColor: Colors.white),
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            child: result == null
                ? const _NoResult()
                : _TreasureContent(result: result, share: share),
          ),
        ),
      ),
    );
  }
}

class _TreasureContent extends StatelessWidget {
  const _TreasureContent({required this.result, required this.share});

  final GameResult result;
  final ShareCertificate share;

  /// Ouvre le menu de partage. S'il échoue (aucune application de partage,
  /// erreur du système), le joueur voit un message au lieu d'un plantage.
  Future<void> _share(BuildContext context, Certificate certificate) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await share(certificate);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Partage impossible, réessaie plus tard.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Règle 10 : `null` si des étapes manquent.
    final certificate = Certificate.fromResult(result);

    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: () => context.go(AppRoutes.adventures),
            icon: const Icon(Icons.close),
            tooltip: 'Fermer',
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Center(
              child: ConstrainedBox(
                // Sur tablette, le contenu ne s'étire pas trop.
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    const TreasureChest(),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      child: Text(
                        certificate != null
                            ? 'Trésor trouvé !'
                            : 'Aventure terminée',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      certificate != null
                          ? 'Tu as terminé « ${result.adventureTitle} »'
                          : result.adventureTitle,
                      style: textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (result.letters.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _CodeTiles(letters: result.letters),
                    ],
                    const SizedBox(height: 24),
                    _Stats(result: result),
                    const SizedBox(height: 16),
                    if (certificate != null)
                      _CertificateCard(certificate: certificate)
                    else
                      const _MissingStepsNote(),
                    const SizedBox(height: 24),
                    if (certificate != null)
                      _ShareButton(
                        onPressed: () => _share(context, certificate),
                      ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.adventures),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size(48, 48),
                      ),
                      child: const Text('Retour aux aventures'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Les lettres gagnées, en tuiles dorées (le code secret).
class _CodeTiles extends StatelessWidget {
  const _CodeTiles({required this.letters});

  final List<String> letters;

  @override
  Widget build(BuildContext context) {
    final gold = context.kenzColors;
    return Semantics(
      label: 'Code du trésor : ${letters.join()}',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final letter in letters)
            Container(
              width: 36,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: gold.goldContainer,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: gold.gold, width: 1.5),
              ),
              child: Text(
                letter,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: gold.onGoldContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Score, temps et étapes, dans trois cases.
class _Stats extends StatelessWidget {
  const _Stats({required this.result});

  final GameResult result;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            value: FrenchFormat.number(result.score),
            label: 'points',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            value: FrenchFormat.duration(result.duration),
            label: 'temps',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            value: '${result.solvedSteps}/${result.totalSteps}',
            label: 'étapes',
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: '$label : $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                value,
                style: textTheme.titleLarge?.copyWith(
                  color: context.kenzColors.gold,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(label, style: textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

/// Carte « Certificat d'explorateur » (fond crème, bord doré).
class _CertificateCard extends StatelessWidget {
  const _CertificateCard({required this.certificate});

  final Certificate certificate;

  // Couleurs fixes : la carte reste claire sur le fond vert, quel que soit
  // le thème (contraste du texte brun sur crème > 7:1).
  static const Color _cream = Color(0xFFFFF8EA);
  static const Color _ink = Color(0xFF3B2A08);
  static const Color _inkSoft = Color(0xFF6E5524);

  @override
  Widget build(BuildContext context) {
    final gold = context.kenzColors;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: 'Certificat d’explorateur, ${certificate.subtitle}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.gold, width: 2),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: gold.gold,
              child: Icon(
                Icons.workspace_premium,
                color: gold.onGoldContainer,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Certificat d’explorateur',
                    style: textTheme.titleMedium?.copyWith(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    certificate.subtitle,
                    style: textTheme.bodyMedium?.copyWith(color: _inkSoft),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gros bouton doré « Partager le certificat ».
class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final gold = context.kenzColors;
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: gold.gold,
          foregroundColor: const Color(0xFF3B2800),
          minimumSize: const Size.fromHeight(56),
          textStyle: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        icon: const Icon(Icons.share),
        label: const Text('Partager le certificat'),
      ),
    );
  }
}

/// Règle 10 : pas de certificat s'il manque des étapes.
class _MissingStepsNote extends StatelessWidget {
  const _MissingStepsNote();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.info_outline),
        SizedBox(width: 12),
        Expanded(
          child: Text('Termine toutes les étapes pour obtenir le certificat.'),
        ),
      ],
    );
  }
}

class _NoResult extends StatelessWidget {
  const _NoResult();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Aucun résultat à afficher.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.adventures),
              child: const Text('Retour aux aventures'),
            ),
          ],
        ),
      ),
    );
  }
}
