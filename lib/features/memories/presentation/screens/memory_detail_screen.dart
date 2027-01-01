import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/services/audio_note_service.dart';
import '../../../adventures/presentation/widgets/message_view.dart';
import '../../domain/memory.dart';
import '../memories_cubit.dart';
import '../memories_state.dart';
import '../memory_title.dart';
import '../widgets/audio_note_recorder.dart';
import '../widgets/memory_photo.dart';

/// Écran d'un souvenir : photo (Hero depuis la liste), note, date,
/// lieu, et bouton pour le supprimer.
class MemoryDetailScreen extends StatelessWidget {
  const MemoryDetailScreen({super.key, required this.memoryId, this.audio});

  final String memoryId;

  /// Lecteur de la note vocale (`null` : le vrai).
  final AudioNoteService? audio;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MemoriesCubit, MemoriesState>(
      builder: (context, state) {
        // switch exhaustif sur l'état sealed.
        final Widget body = switch (state) {
          MemoriesLoading() => const Center(child: CircularProgressIndicator()),
          MemoriesLoaded(:final memories) => _findIn(memories),
          MemoriesEmpty() => const _NotFound(),
          MemoriesError(:final message) => MessageView(
            icon: Icons.error_outline,
            title: context.tr('Souvenir indisponible'),
            message: context.tr(message),
          ),
        };
        return Scaffold(
          appBar: AppBar(title: Text(context.tr('Souvenir'))),
          body: body,
        );
      },
    );
  }

  Widget _findIn(List<Memory> memories) {
    for (final memory in memories) {
      if (memory.id == memoryId) {
        return _MemoryDetails(memory: memory, audio: audio);
      }
    }
    return const _NotFound();
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return MessageView(
      icon: Icons.search_off,
      title: context.tr('Souvenir introuvable'),
      message: context.tr('Il a peut-être été supprimé.'),
      action: FilledButton(
        onPressed: () => context.go(AppRoutes.map),
        child: Text(context.tr('Voir mes souvenirs')),
      ),
    );
  }
}

class _MemoryDetails extends StatelessWidget {
  const _MemoryDetails({required this.memory, this.audio});

  final Memory memory;
  final AudioNoteService? audio;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Supprimer ce souvenir ?')),
        content: Text(
          context.tr(
            'La photo, la note et l’audio seront effacés du téléphone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Annuler')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Supprimer')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    // On quitte l'écran avant de supprimer : il n'affiche pas
    // « introuvable » pendant un instant.
    final cubit = context.read<MemoriesCubit>();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.map);
    }
    await cubit.delete(memory.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final photo = memory.photoPath;
    final note = memory.note;
    final position = memory.position;
    final step = memory.stepName;
    final audioPath = memory.audioPath;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Hero(
                tag: memoryHeroTag(memory.id),
                child: MemoryPhoto(
                  path: photo,
                  semanticLabel: context.tr('Photo : {name}', {
                    'name': memory.titleIn(context),
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          memory.titleIn(context),
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          context.date(memory.createdAt),
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        if (note != null) ...[
          const SizedBox(height: 16),
          Text(note, style: textTheme.bodyLarge),
        ],
        if (audioPath != null) ...[
          const SizedBox(height: 16),
          AudioNotePlayer(path: audioPath, service: audio),
        ],
        const SizedBox(height: 16),
        if (step != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.flag),
            title: Text(context.tr('Étape : {name}', {'name': step})),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(position == null ? Icons.location_off : Icons.place),
          title: Text(
            position == null
                ? context.tr('Position inconnue')
                : '${position.lat.toStringAsFixed(4)}, '
                      '${position.lon.toStringAsFixed(4)}',
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _confirmDelete(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.error,
            minimumSize: const Size.fromHeight(48),
          ),
          icon: const Icon(Icons.delete_outline),
          label: Text(context.tr('Supprimer ce souvenir')),
        ),
      ],
    );
  }
}
