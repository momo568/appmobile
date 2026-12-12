import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../adventures/presentation/widgets/message_view.dart';
import '../../domain/memory.dart';
import '../memories_cubit.dart';
import '../memories_state.dart';
import '../widgets/memories_map.dart';
import '../widgets/memory_tile.dart';

/// Les deux façons de voir les souvenirs.
enum MemoriesView { map, list }

/// Onglet « Carte » : les souvenirs sur une carte OpenStreetMap,
/// ou en liste.
class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  MemoriesView _view = MemoriesView.map;

  void _open(Memory memory) => context.push(AppRoutes.memory(memory.id));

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
            final MemoriesLoaded loaded => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _ViewSwitch(
                    view: _view,
                    onChanged: (view) => setState(() => _view = view),
                  ),
                ),
                Expanded(
                  child: switch (_view) {
                    MemoriesView.map => _MapView(state: loaded, onOpen: _open),
                    MemoriesView.list => _ListView(
                      memories: loaded.memories,
                      onOpen: _open,
                    ),
                  },
                ),
              ],
            ),
          };
        },
      ),
    );
  }
}

/// Boutons « Carte » / « Liste ».
class _ViewSwitch extends StatelessWidget {
  const _ViewSwitch({required this.view, required this.onChanged});

  final MemoriesView view;
  final ValueChanged<MemoriesView> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<MemoriesView>(
        segments: const [
          ButtonSegment(
            value: MemoriesView.map,
            icon: Icon(Icons.map),
            label: Text('Carte'),
          ),
          ButtonSegment(
            value: MemoriesView.list,
            icon: Icon(Icons.view_list),
            label: Text('Liste'),
          ),
        ],
        selected: {view},
        onSelectionChanged: (selection) => onChanged(selection.first),
      ),
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView({required this.state, required this.onOpen});

  final MemoriesLoaded state;
  final ValueChanged<Memory> onOpen;

  @override
  Widget build(BuildContext context) {
    final located = state.located.length;
    final hidden = state.memories.length - located;
    return Stack(
      children: [
        MemoriesMap(memories: state.memories, onMemoryTap: onOpen),
        // Les souvenirs sans position ne sont pas sur la carte : on le dit.
        if (hidden > 0)
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.location_off),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        hidden == 1
                            ? '1 souvenir sans position : il est dans la liste.'
                            : '$hidden souvenirs sans position : ils sont '
                                  'dans la liste.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.memories, required this.onOpen});

  final List<Memory> memories;
  final ValueChanged<Memory> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      // Place en bas pour que le bouton ne cache pas la dernière carte.
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: memories.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final memory = memories[index];
        return MemoryTile(memory: memory, onTap: () => onOpen(memory));
      },
    );
  }
}
