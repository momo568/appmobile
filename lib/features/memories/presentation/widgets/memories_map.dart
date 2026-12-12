import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/utils/map_frame.dart';
import '../../domain/memory.dart';
import 'memory_photo.dart';

/// Carte OpenStreetMap des souvenirs : un repère par souvenir placé.
///
/// Toucher un repère appelle [onMemoryTap] (l'écran ouvre le détail).
class MemoriesMap extends StatelessWidget {
  const MemoriesMap({
    super.key,
    required this.memories,
    required this.onMemoryTap,
  });

  /// Seuls les souvenirs qui ont une position sont affichés.
  final List<Memory> memories;
  final ValueChanged<Memory> onMemoryTap;

  @override
  Widget build(BuildContext context) {
    final located = [
      for (final memory in memories)
        if (memory.position case final position?) (memory, position),
    ];
    final frame = MapFrame.forPoints([for (final (_, p) in located) p]);

    return FlutterMap(
      options: _options(frame),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // Demandé par OpenStreetMap pour identifier l'application.
          userAgentPackageName: 'tn.sesame.kenz',
        ),
        MarkerLayer(
          markers: [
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
      label: 'Souvenir : ${memory.displayTitle}',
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
