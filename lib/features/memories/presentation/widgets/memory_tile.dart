import 'package:flutter/material.dart';

import '../../../../core/l10n/translations.dart';
import '../../domain/memory.dart';
import '../memory_title.dart';
import 'memory_photo.dart';

/// Un souvenir dans la liste : vignette, titre, date et contenu.
class MemoryTile extends StatelessWidget {
  const MemoryTile({super.key, required this.memory, required this.onTap});

  final Memory memory;
  final VoidCallback onTap;

  /// « photo, note » : ce que contient le souvenir, pour TalkBack.
  String _contents(BuildContext context) => [
    if (memory.hasPhoto) context.tr('photo'),
    if (memory.hasNote) context.tr('note'),
    if (memory.hasAudio) context.tr('audio'),
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final title = memory.titleIn(context);
    final date = context.date(memory.createdAt);
    final photo = memory.photoPath;
    final step = memory.stepName;

    return Semantics(
      button: true,
      label: context.tr('{title}, {date}, contient : {contents}', {
        'title': title,
        'date': date,
        'contents': _contents(context),
      }),
      excludeSemantics: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 64,
                    child: photo == null
                        ? ColoredBox(
                            color: colors.secondaryContainer,
                            child: Icon(
                              memory.hasAudio ? Icons.mic : Icons.notes,
                              color: colors.onSecondaryContainer,
                            ),
                          )
                        : Hero(
                            tag: memoryHeroTag(memory.id),
                            child: MemoryPhoto(path: photo),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step == null || step == title
                            ? date
                            : '$date · $step',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Petites icônes du contenu.
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (memory.hasPhoto) const _ContentIcon(Icons.photo_camera),
                    if (memory.hasNote) const _ContentIcon(Icons.notes),
                    if (memory.hasAudio) const _ContentIcon(Icons.mic),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContentIcon extends StatelessWidget {
  const _ContentIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
    );
  }
}
