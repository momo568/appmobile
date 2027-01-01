import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/l10n/translations.dart';
import '../../../adventures/presentation/widgets/message_view.dart';
import '../../domain/memory.dart';
import '../../domain/solved_step.dart';
import '../memories_cubit.dart';
import '../memories_state.dart';
import '../solved_steps_cubit.dart';
import '../solved_steps_state.dart';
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

  /// Vrai quand l'onglet Carte est affiché.
  bool _visible = false;

  void _open(Memory memory) => context.push(AppRoutes.memory(memory.id));

  void _openAdventure(SolvedStep step) =>
      context.push(AppRoutes.adventure(step.adventureId));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Les onglets restent en mémoire : TickerMode dit si celui-ci est
    // affiché. À chaque retour sur la carte, on relit les étapes
    // réussies (une partie a pu avancer entre-temps).
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      context.read<SolvedStepsCubit>().load();
    }
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) {
    final played = context.watch<SolvedStepsCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Mes souvenirs')),
        actions: [
          // Bonus : les lieux Wikipédia autour du joueur.
          IconButton(
            tooltip: context.tr('Sites historiques à proximité'),
            icon: const Icon(Icons.account_balance),
            onPressed: () => context.push(AppRoutes.nearby),
          ),
          IconButton(
            tooltip: context.tr('Réglages'),
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newMemory),
        icon: const Icon(Icons.add_a_photo),
        label: Text(context.tr('Nouveau souvenir')),
      ),
      body: BlocBuilder<MemoriesCubit, MemoriesState>(
        builder: (context, state) {
          // switch exhaustif sur l'état sealed : un cas par état.
          return switch (state) {
            MemoriesLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            // Pas de souvenir, mais une aventure jouée : on la montre.
            MemoriesEmpty() when played.adventures.isNotEmpty => _MapView(
              memories: const [],
              played: played,
              onOpen: _open,
              onOpenStep: _openAdventure,
            ),
            MemoriesEmpty() => MessageView(
              icon: Icons.photo_library_outlined,
              title: context.tr('Aucun souvenir pour l’instant'),
              message: context.tr(
                'Ajoute une photo, une note ou un audio pour garder '
                'une trace de ta visite.',
              ),
            ),
            MemoriesError(:final message) => MessageView(
              icon: Icons.error_outline,
              title: context.tr('Souvenirs indisponibles'),
              message: context.tr(message),
              action: FilledButton(
                onPressed: () => context.read<MemoriesCubit>().load(),
                child: Text(context.tr('Réessayer')),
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
                    MemoriesView.map => _MapView(
                      memories: loaded.memories,
                      played: played,
                      onOpen: _open,
                      onOpenStep: _openAdventure,
                    ),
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
        segments: [
          ButtonSegment(
            value: MemoriesView.map,
            icon: Icon(Icons.map),
            label: Text(context.tr('Carte')),
          ),
          ButtonSegment(
            value: MemoriesView.list,
            icon: Icon(Icons.view_list),
            label: Text(context.tr('Liste')),
          ),
        ],
        selected: {view},
        onSelectionChanged: (selection) => onChanged(selection.first),
      ),
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView({
    required this.memories,
    required this.played,
    required this.onOpen,
    required this.onOpenStep,
  });

  final List<Memory> memories;
  final SolvedStepsState played;
  final ValueChanged<Memory> onOpen;
  final ValueChanged<SolvedStep> onOpenStep;

  @override
  Widget build(BuildContext context) {
    final hidden = memories.where((memory) => memory.position == null).length;
    final map = Stack(
      children: [
        MemoriesMap(
          memories: memories,
          onMemoryTap: onOpen,
          solvedSteps: played.steps,
          onStepTap: onOpenStep,
          focus: played.focus,
        ),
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
                            ? context.tr(
                                '1 souvenir sans position : il est dans la liste.',
                              )
                            : context.tr(
                                '{n} souvenirs sans position : ils sont dans la liste.',
                                {'n': hidden},
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
    // Une seule aventure : rien à choisir.
    if (played.adventures.length < 2) return map;
    return Column(
      children: [
        _AdventureChips(played: played),
        Expanded(child: map),
      ],
    );
  }
}

/// Pastilles « Toutes », « Sbeitla », « Sfax » : la carte va sur la ville.
class _AdventureChips extends StatelessWidget {
  const _AdventureChips({required this.played});

  final SolvedStepsState played;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SolvedStepsCubit>();
    // Sans hauteur fixe : les pastilles grandissent avec la taille du texte.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(context.tr('Toutes')),
            selected: played.selectedId == null,
            onSelected: (_) => cubit.select(null),
          ),
          for (final adventure in played.adventures) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(adventure.city),
              selected: adventure.id == played.selectedId,
              onSelected: (_) => cubit.select(adventure.id),
            ),
          ],
        ],
      ),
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
