import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';

/// Photo d'un souvenir, lue depuis le téléphone.
///
/// Si le fichier a disparu, on affiche une icône à la place.
class MemoryPhoto extends StatelessWidget {
  const MemoryPhoto({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.semanticLabel = 'Photo du souvenir',
  });

  final String path;
  final BoxFit fit;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Image.file(
      File(path),
      fit: fit,
      semanticLabel: semanticLabel,
      // Petite image en mémoire : on ne décode pas la photo en 4000 px.
      cacheWidth: 1200,
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: colors.onSurfaceVariant,
            semanticLabel: context.tr('Photo introuvable'),
          ),
        ),
      ),
    );
  }
}

/// Le tag Hero partagé par la vignette de la liste et la grande photo.
String memoryHeroTag(String memoryId) => 'memory-photo-$memoryId';
