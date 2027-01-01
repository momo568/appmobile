import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/services/certificate_pdf_service.dart';
import '../../../settings/presentation/settings_cubit.dart';
import '../../domain/certificate.dart';
import '../certificate_texts.dart';
import '../widgets/certificate_paper.dart';

/// Envoie le PDF au menu du téléphone. Remplaçable dans les tests.
typedef SharePdf = Future<void> Function(Uint8List pdf, String title);

/// « Mon certificat » (route `/certificate`) : le joueur écrit son nom, voit
/// son diplôme, puis l'enregistre ou le partage en PDF.
class CertificateScreen extends StatefulWidget {
  const CertificateScreen({
    super.key,
    required this.certificate,
    this.share = sharePdfWithSystem,
  });

  final Certificate certificate;
  final SharePdf share;

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  /// 2,5 pixels par point : 240 points par pouce, net une fois imprimé.
  static const double _printRatio = 2.5;

  /// Assez pour un nom complet, et il tient sur une ligne.
  static const int _maxNameLength = 40;

  /// Retrouve le dessin du certificat pour en faire une image.
  final _paperKey = GlobalKey();

  late final _name = TextEditingController(
    // Le nom déjà écrit la dernière fois.
    text: context.read<SettingsCubit>().state.playerName,
  );

  bool _nameMissing = false;

  /// Vrai pendant la création du PDF : un 2e appui est ignoré.
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final translations = context.translations;
    final settings = context.read<SettingsCubit>();
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await settings.changePlayerName(name);
      final picture = await _takePicture();
      // `compute` : le PDF se fabrique à côté (dans un « isolate »),
      // l'écran ne se fige pas.
      final pdf = await compute(buildCertificatePdf, picture);
      await widget.share(
        pdf,
        translations.tr('Mon certificat d’explorateur Kenz'),
      );
    } on Object {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            translations.tr('Impossible de créer le PDF, réessaie.'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Photographie le certificat affiché : ses pixels, prêts pour le PDF.
  Future<RawPicture> _takePicture() async {
    final paper = _paperKey.currentContext?.findRenderObject();
    if (paper is! RenderRepaintBoundary) {
      throw StateError("Le certificat n'est pas affiché.");
    }
    final image = await paper.toImage(pixelRatio: _printRatio);
    try {
      // Sans format demandé, Flutter donne les pixels bruts (RGBA).
      final data = await image.toByteData();
      if (data == null) throw StateError('Image du certificat illisible.');
      return (
        pixels: data.buffer.asUint8List(),
        width: image.width,
        height: image.height,
      );
    } finally {
      image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final certificate = widget.certificate;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mon certificat'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(_maxNameLength),
                    ],
                    // Le nom s'écrit en direct sur le certificat.
                    onChanged: (_) => setState(() => _nameMissing = false),
                    decoration: InputDecoration(
                      labelText: context.tr('Ton nom sur le certificat'),
                      hintText: context.tr('Prénom et nom'),
                      errorText: _nameMissing
                          ? context.tr('Écris ton nom pour créer le PDF.')
                          : null,
                      prefixIcon: const Icon(Icons.edit_outlined),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    label: context.tr(
                      'Certificat d’explorateur, {subtitle}',
                      {'subtitle': certificate.subtitle(context.translations)},
                    ),
                    excludeSemantics: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      // Le diplôme garde sa vraie taille ; seul l'affichage
                      // est réduit à la largeur de l'écran.
                      child: FittedBox(
                        child: RepaintBoundary(
                          key: _paperKey,
                          child: CertificatePaper(
                            certificate: certificate,
                            playerName: _name.text.trim(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _busy ? null : _export,
                    icon: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.picture_as_pdf),
                    label: Text(
                      _busy
                          ? context.tr('Préparation du PDF…')
                          : context.tr('Enregistrer ou partager le PDF'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
