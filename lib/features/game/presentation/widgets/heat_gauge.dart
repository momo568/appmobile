import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../domain/heat.dart';

/// Jauge « chaud / froid » : du bleu (froid) au rouge (brûlant).
///
/// Le curseur glisse avec un `AnimatedAlign` (animation implicite).
class HeatGauge extends StatelessWidget {
  const HeatGauge({super.key, required this.distance});

  /// Distance au lieu en mètres (`null` sans position GPS).
  final double? distance;

  static const _colors = [
    Color(0xFF5AA9E6),
    Color(0xFF9FD8C4),
    Color(0xFFF6C453),
    Color(0xFFF08A3C),
    Color(0xFFE4572E),
  ];

  @override
  Widget build(BuildContext context) {
    final meters = distance;
    final heat = meters == null ? null : Heat.fromDistance(meters);
    final level = meters == null ? 0.0 : Heat.gaugeLevel(meters);
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: heat == null
          ? context.tr('Chaleur : en attente du GPS')
          : context.tr('Chaleur : {heat}', {'heat': context.tr(heat.label)}),
      excludeSemantics: true,
      child: Column(
        children: [
          // « Directional » : en arabe, « Froid » est à droite, et la barre
          // est retournée avec lui.
          SizedBox(
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: _colors,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                if (heat != null)
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    // -1 = au début (froid), 1 = à la fin (brûlant).
                    alignment: AlignmentDirectional(level * 2 - 1, 0),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              Color.lerp(_colors.first, _colors.last, level) ??
                              _colors.last,
                          width: 5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(context.tr('Froid'), style: textTheme.labelLarge),
              Expanded(
                child: Text(
                  heat == null
                      ? context.tr('Recherche du GPS…')
                      : context.tr(heat.label),
                  textAlign: TextAlign.center,
                  // Couleur « erreur » du thème : rouge bien lisible,
                  // en thème clair comme en thème sombre.
                  style: textTheme.labelLarge?.copyWith(
                    color: heat == null || heat == Heat.cold
                        ? null
                        : Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(context.tr('Brûlant'), style: textTheme.labelLarge),
            ],
          ),
        ],
      ),
    );
  }
}
