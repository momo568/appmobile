import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../core/utils/map_frame.dart';
import '../../domain/memory.dart';
import '../../domain/solved_step.dart';
import '../memory_title.dart';
import 'memory_photo.dart';

/// Carte OpenStreetMap des souvenirs : un repère rond par souvenir placé
/// et un drapeau par étape réussie.
///
/// Toucher un souvenir appelle [onMemoryTap] (l'écran ouvre le détail),
/// toucher une étape appelle [onStepTap] (l'écran ouvre l'aventure).
class MemoriesMap extends StatelessWidget {
  const MemoriesMap({
    super.key,
    required this.memories,
    required this.onMemoryTap,
    this.solvedSteps = const [],
    this.onStepTap,
    this.focus,
  });

  /// Seuls les souvenirs qui ont une position sont affichés.
  final List<Memory> memories;
  final ValueChanged<Memory> onMemoryTap;

  /// Étapes réussies des aventures (en cours ou terminées).
  final List<SolvedStep> solvedSteps;
  final ValueChanged<SolvedStep>? onStepTap;

  /// Points à cadrer (l'aventure choisie). `null` = tous les repères.
  final List<LatLon>? focus;

  @override
  Widget build(BuildContext context) {
    final located = [
      for (final memory in memories)
        if (memory.position case final position?) (memory, position),
    ];
    // Sans choix, le cadrage englobe les souvenirs et les étapes.
    final points =
        focus ??
        [
          for (final (_, p) in located) p,
          for (final step in solvedSteps) step.position,
        ];

    return FlutterMap(
      // `FlutterMap` lit sa position une seule fois, à sa création. Autres
      // points à cadrer = autre clé : la carte est recréée au bon endroit.
      key: ValueKey([for (final p in points) '${p.lat},${p.lon}'].join(';')),
      options: _options(MapFrame.forPoints(points)),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // Demandé par OpenStreetMap pour identifier l'application.
          userAgentPackageName: 'tn.sesame.kenz',
        ),
        MarkerLayer(
          markers: [
            // Les étapes d'abord : les souvenirs sont dessinés par-dessus.
            for (final step in solvedSteps)
              Marker(
                point: LatLng(step.position.lat, step.position.lon),
                width: 48,
                height: 48,
                child: _StepMarker(
                  step: step,
                  onTap: () => onStepTap?.call(step),
                ),
              ),
            for (final (memory, position) in located)
              Marker(
                point: LatLng(position.lat, position.lon),
                // 48 dp : taille minimale d'une cible tactile.
                width: 48,
                height: 48,
                child: _MemoryMarker(
                  memory: memory,
                  onTap: () => onMemoryTap(memory),
                ),
              ),
          ],
        ),
        // En bas à gauche : le bouton « Nouveau souvenir » est à droite.
        SimpleAttributionLayer.singleLink(
          text: '© OpenStreetMap',
          alignment: Alignment.bottomLeft,
        ),
      ],
    );
  }

  /// Position de départ de la carte, selon le cadrage choisi.
  MapOptions _options(MapFrame frame) {
    // switch exhaustif sur la sealed class MapFrame.
    return switch (frame) {
      CountryFrame() => MapOptions(
        initialCenter: LatLng(CountryFrame.center.lat, CountryFrame.center.lon),
        initialZoom: CountryFrame.zoom,
      ),
      PointFrame(:final point) => MapOptions(
        initialCenter: LatLng(point.lat, point.lon),
        initialZoom: PointFrame.zoom,
      ),
      BoundsFrame(:final points) => MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: [for (final p in points) LatLng(p.lat, p.lon)],
          padding: const EdgeInsets.all(48),
          maxZoom: 17,
        ),
      ),
    };
  }
}

/// Repère rond : la photo du souvenir, ou une icône s'il n'en a pas.
class _MemoryMarker extends StatelessWidget {
  const _MemoryMarker({required this.memory, required this.onTap});

  final Memory memory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final photo = memory.photoPath;

    return Semantics(
      // Nœud à part : sinon TalkBack fusionne le repère avec la carte.
      container: true,
      button: true,
      label: context.tr('Souvenir : {title}', {
        'title': memory.titleIn(context),
      }),
      // Double appui de TalkBack = toucher le repère.
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
          ),
          child: ClipOval(
            child: photo == null
                ? Icon(
                    memory.hasAudio ? Icons.mic : Icons.notes,
                    color: colors.onPrimary,
                  )
                : MemoryPhoto(path: photo),
          ),
        ),
      ),
    );
  }
}

/// Repère carré avec un drapeau : une étape réussie.
///
/// Forme et icône différentes du repère rond des souvenirs : on les
/// distingue sans se fier à la couleur seule.
class _StepMarker extends StatelessWidget {
  const _StepMarker({required this.step, required this.onTap});

  final SolvedStep step;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      button: true,
      label: context.tr('Étape réussie : {step}, {adventure}', {
        'step': step.name,
        'adventure': step.adventureTitle,
      }),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: colors.tertiary,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
          ),
          child: Icon(Icons.flag, color: colors.onTertiary),
        ),
      ),
    );
  }
}
