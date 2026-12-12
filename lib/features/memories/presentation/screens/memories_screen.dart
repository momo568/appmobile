import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../adventures/presentation/widgets/message_view.dart';
import '../memories_cubit.dart';
import '../memories_state.dart';
import '../widgets/memory_tile.dart';

/// Onglet « Carte » : la liste des souvenirs.
///
/// La carte OpenStreetMap des souvenirs viendra s'ajouter au-dessus.
class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes souvenirs'),
        actions: [
          IconButton(
            tooltip: 'Réglages',
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newMemory),
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Nouveau souvenir'),
      ),
      body: BlocBuilder<MemoriesCubit, MemoriesState>(
        builder: (context, state) {
          // switch exhaustif sur l'état sealed : un cas par état.
          return switch (state) {
            MemoriesLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            MemoriesEmpty() => const MessageView(
              icon: Icons.photo_library_outlined,
              title: 'Aucun souvenir pour l’instant',
              message:
                  'Ajoute une photo, une note ou un audio pour garder '
                  'une trace de ta visite.',
            ),
            MemoriesError(:final message) => MessageView(
              icon: Icons.error_outline,
              title: 'Souvenirs indisponibles',
              message: message,
              action: FilledButton(
                onPressed: () => context.read<MemoriesCubit>().load(),
                child: const Text('Réessayer'),
              ),
            ),
            MemoriesLoaded(:final memories) => ListView.separated(
              // Place en bas pour que le bouton ne cache pas la dernière carte.
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: memories.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final memory = memories[index];
                return MemoryTile(
                  memory: memory,
                  onTap: () => context.push(AppRoutes.memory(memory.id)),
                );
              },
            ),
          };
        },
      ),
    );
  }
}
