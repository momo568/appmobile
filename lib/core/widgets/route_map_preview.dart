import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/l10n/translations.dart';
import '../theme/kenz_colors.dart';
import '../utils/geo_utils.dart';
import 'card_header.dart';

/// Carte « Parcours · N étapes » : petite carte OpenStreetMap où les étapes
/// sont reliées en pointillés ; la dernière (le trésor) porte une étoile.
///
/// Elle reçoit une simple liste de [LatLon] et ne dépend d'aucune entité.
/// Exemple : `RouteMapPreview(points: [for (final s in steps) (lat: s.lat, lon: s.lon)])`.
class RouteMapPreview extends StatelessWidget {
  const RouteMapPreview({
    super.key,
    required this.points,
    this.mapHeight = 160,
  });

  /// Positions des étapes, dans l'ordre du parcours.
  final List<LatLon> points;

  final double mapHeight;

  @override
  Widget build(BuildContext context) {
    final count = points.length;
    final stepsLabel = context.count(count, 'étape', 'étapes');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardHeader(
              icon: Icons.route,
              title: context.tr('Parcours · {steps}', {'steps': stepsLabel}),
            ),
            const SizedBox(height: 12),
            if (points.isEmpty)
              Text(context.tr('Aucune étape à afficher.'))
            else
              Semantics(
                container: true,
                label: context.tr('Carte du parcours : {steps}', {
                  'steps': stepsLabel,
                }),
                child: ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: mapHeight,
                      child: _RouteMap(points: points),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.points});

  final List<LatLon> points;

  @override
  Widget build(BuildContext context) {
    // flutter_map utilise son propre type de coordonnées : LatLng.
    final latLngs = [for (final point in points) LatLng(point.lat, point.lon)];
    final colorScheme = Theme.of(context).colorScheme;
    final lastIndex = latLngs.length - 1;

    return FlutterMap(
      options: MapOptions(
        // Cadre la carte pour voir toutes les étapes.
        initialCameraFit: CameraFit.coordinates(
          coordinates: latLngs,
          padding: const EdgeInsets.all(24),
          maxZoom: 17,
        ),
        // Aperçu fixe : le doigt fait défiler l'écran, pas la carte.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // Demandé par OpenStreetMap pour identifier l'application.
          userAgentPackageName: 'tn.sesame.kenz',
        ),
        PolylineLayer(
          polylines: [
            Polyline(
              points: latLngs,
              strokeWidth: 4,
              color: colorScheme.primary,
              pattern: const StrokePattern.dotted(),
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (var i = 0; i < latLngs.length; i++)
              i == lastIndex
                  ? Marker(
                      point: latLngs[i],
                      width: 28,
                      height: 28,
                      child: const _TreasureMarker(),
                    )
                  : Marker(
                      point: latLngs[i],
                      width: 16,
                      height: 16,
                      child: const _StepMarker(),
                    ),
          ],
        ),
        SimpleAttributionLayer.singleLink(text: '© OpenStreetMap'),
      ],
    );
  }
}

/// Point d'une étape : rond vert bordé de blanc.
class _StepMarker extends StatelessWidget {
  const _StepMarker();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}

/// Dernière étape : le trésor, rond doré avec une étoile.
class _TreasureMarker extends StatelessWidget {
  const _TreasureMarker();

  @override
  Widget build(BuildContext context) {
    final colors = context.kenzColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.gold,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(Icons.star, size: 16, color: KenzColors.onGold),
    );
  }
}
