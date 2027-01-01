import 'package:flutter/material.dart';

import '../../core/l10n/translations.dart';
import '../services/torch_service.dart';
import 'torch_toggle.dart';

/// Bouton « lampe torche » à mettre dans une barre d'écran (ex. le jeu),
/// pour éclairer le chemin le soir sur le site.
///
/// La lampe passe par un [TorchService] (un faux dans les tests).
/// Elle s'éteint toute seule quand on quitte l'écran.
class TorchButton extends StatefulWidget {
  const TorchButton({super.key, this.service});

  /// `null` : la vraie lampe du téléphone, créée au premier appui.
  final TorchService? service;

  @override
  State<TorchButton> createState() => _TorchButtonState();
}

class _TorchButtonState extends State<TorchButton> {
  TorchService? _created;
  TorchService get _service =>
      widget.service ?? (_created ??= DeviceTorchService());

  bool _isOn = false;

  /// Vrai pendant l'allumage : un 2e appui rapide est ignoré.
  bool _busy = false;

  @override
  void dispose() {
    // On ne laisse jamais la lampe allumée en quittant l'écran.
    if (_isOn) _service.turnOff();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_busy) return;
    _busy = true;
    try {
      if (_isOn) {
        await _service.turnOff();
        if (mounted) setState(() => _isOn = false);
        return;
      }
      final result = await _service.turnOn();
      if (!mounted) return;
      // switch exhaustif sur l'enum : un message clair pour chaque échec.
      final message = switch (result) {
        TorchResult.on => null,
        TorchResult.unavailable => context.tr(
          'Pas de lampe torche sur ce téléphone.',
        ),
        TorchResult.busy => context.tr(
          'Lampe indisponible : la caméra est déjà utilisée.',
        ),
      };
      if (message == null) {
        setState(() => _isOn = true);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TorchToggle(isOn: _isOn, onPressed: _toggle);
  }
}
