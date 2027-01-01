import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/torch_toggle.dart';

/// Ouvre la caméra en plein écran et renvoie le texte du premier QR code lu
/// (`null` si le joueur revient en arrière).
///
/// `mobile_scanner` demande lui-même la permission de la caméra.
Future<String?> openQrScanner(BuildContext context) {
  return Navigator.of(context)
      .push<String>(MaterialPageRoute(builder: (_) => const QrScannerScreen()));
}

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  /// Pilote la caméra : sert ici à allumer le flash (lampe torche).
  final MobileScannerController _controller = MobileScannerController();

  /// Évite de fermer l'écran deux fois si plusieurs images sont lues.
  bool _done = false;

  @override
  void dispose() {
    // Libère la caméra (et éteint le flash) en quittant l'écran.
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        _done = true;
        Navigator.of(context).pop(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Scanner le QR code')),
        actions: [
          // Flash de l'appareil photo, pour lire un code dans le noir.
          // On écoute la caméra : le bouton suit l'état réel du flash.
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) => switch (state.torchState) {
              // Pas de flash sur ce téléphone : pas de bouton.
              TorchState.unavailable => const SizedBox.shrink(),
              TorchState.on => TorchToggle(
                isOn: true,
                onPressed: _controller.toggleTorch,
              ),
              TorchState.off || TorchState.auto => TorchToggle(
                isOn: false,
                onPressed: _controller.toggleTorch,
              ),
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            // Caméra refusée ou absente : message clair.
            errorBuilder: (context, error) => _CameraError(error: error),
          ),
          // Cadre de visée au centre de l'écran.
          IgnorePointer(
            child: Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 32,
            child: Text(
              context.tr('Place le code Kenz dans le cadre'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(blurRadius: 6)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            denied
                ? context.tr(
                    "Kenz a besoin de la caméra pour lire le QR code. "
                    "Autorise-la dans les réglages du téléphone, "
                    "ou reviens en arrière et tape le code à la main.",
                  )
                : context.tr(
                    "La caméra n'a pas pu démarrer. "
                    "Reviens en arrière et tape le code à la main.",
                  ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
