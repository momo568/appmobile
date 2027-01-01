import 'package:flutter/material.dart';

import '../../core/l10n/translations.dart';

/// Bouton rond « lampe torche » : allumée (rempli) ou éteinte (contour).
///
/// Il ne sait pas allumer la lampe lui-même : il affiche l'état [isOn]
/// et appelle [onPressed]. Le scanner de QR code et le `TorchButton`
/// l'utilisent tous les deux, pour avoir le même bouton partout.
class TorchToggle extends StatelessWidget {
  const TorchToggle({super.key, required this.isOn, required this.onPressed});

  final bool isOn;

  /// `null` : bouton désactivé (pas de lampe sur ce téléphone).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    // IconButton fait déjà 48 dp ; le tooltip sert aussi de nom pour TalkBack.
    return IconButton(
      tooltip: isOn
          ? context.tr('Éteindre la lampe torche')
          : context.tr('Allumer la lampe torche'),
      isSelected: isOn,
      onPressed: onPressed,
      icon: const Icon(Icons.flashlight_off_outlined),
      selectedIcon: const Icon(Icons.flashlight_on),
    );
  }
}
