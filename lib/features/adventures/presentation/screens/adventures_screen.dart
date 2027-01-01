import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';
import '../../domain/entities/adventure.dart';
import '../cubit/adventures_cubit.dart';
import '../cubit/adventures_state.dart';
import '../step_type_ui.dart';
import '../widgets/adventure_card.dart';
import '../widgets/message_view.dart';
import '../widgets/offline_banner.dart';

/// Onglet « Aventures » : la liste des chasses au trésor, avec recherche
/// et filtres. L'écran affiche l'état du [AdventuresCubit], rien de plus.
class AdventuresScreen extends StatefulWidget {
  const AdventuresScreen({super.key});

  @override
  State<AdventuresScreen> createState() => _AdventuresScreenState();
}

class _AdventuresScreenState extends State<AdventuresScreen> {
  /// Texte de la barre de recherche (vidé par « Effacer les filtres »).
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    context.read<AdventuresCubit>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Sur tablette, le contenu reste centré (720 dp au maximum).
            final side = math.max(20.0, (constraints.maxWidth - 720) / 2);
            return BlocBuilder<AdventuresCubit, AdventuresState>(
              // switch exhaustif sur l'état scellé : un cas oublié ne compile pas.
              builder: (context, state) => switch (state) {
                AdventuresInitial() || AdventuresLoading() => _scroll(side, [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: context.tr('Chargement des aventures'),
                      ),
                    ),
                  ),
                ]),
                AdventuresError(:final message) => _scroll(side, [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(
                      icon: Icons.cloud_off,
                      title: context.tr('Impossible de charger les aventures'),
                      message: context.tr(message),
                      action: FilledButton.icon(
                        onPressed: context.read<AdventuresCubit>().load,
                        icon: const Icon(Icons.refresh),
                        label: Text(context.tr('Réessayer')),
                      ),
                    ),
                  ),
                ]),
                AdventuresEmpty(:final isOffline) => _scroll(side, [
                  if (isOffline) _offlineBanner(context),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(
                      icon: Icons.explore_off,
                      title: context.tr('Aucune aventure pour le moment'),
                      message: context.tr(
                        'De nouvelles chasses au trésor arrivent bientôt.',
                      ),
                      action: OutlinedButton.icon(
                        onPressed: context.read<AdventuresCubit>().refresh,
                        icon: const Icon(Icons.refresh),
                        label: Text(context.tr('Actualiser')),
                      ),
                    ),
                  ),
                ]),
                AdventuresLoaded() => RefreshIndicator(
                  onRefresh: context.read<AdventuresCubit>().refresh,
                  child: _scroll(side, _loadedSlivers(context, state)),
                ),
              },
            );
          },
        ),
      ),
    );
  }

  /// Page qui défile : l'en-tête Kenz, puis le contenu de l'état.
  Widget _scroll(double side, List<Widget> slivers) {
    return CustomScrollView(
      // Permet « tirer pour rafraîchir » même si la liste est courte.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(side, 12, side, 0),
          sliver: const SliverToBoxAdapter(child: _Header()),
        ),
        for (final sliver in slivers)
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: side),
            sliver: sliver,
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _offlineBanner(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.only(top: 16),
      sliver: SliverToBoxAdapter(
        child: OfflineBanner(onRetry: context.read<AdventuresCubit>().refresh),
      ),
    );
  }

  List<Widget> _loadedSlivers(BuildContext context, AdventuresLoaded state) {
    final visible = state.visibleAdventures;
    final textTheme = Theme.of(context).textTheme;
    return [
      if (state.isOffline) _offlineBanner(context),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: _Filters(
            state: state,
            controller: _searchController,
            onClear: _clearFilters,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    context.tr('Aventures'),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Text(
                context.count(visible.length, 'aventure', 'aventures'),
                style: textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
      if (visible.isEmpty)
        SliverToBoxAdapter(
          child: MessageView(
            icon: Icons.search_off,
            title: context.tr('Aucun résultat'),
            message: context.tr(
              'Aucune aventure ne correspond à ta recherche.',
            ),
            action: TextButton(
              onPressed: _clearFilters,
              child: Text(context.tr('Effacer les filtres')),
            ),
          ),
        )
      else
        SliverList.separated(
          itemCount: visible.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final adventure = visible[index];
            return AdventureCard(
              adventure: adventure,
              onTap: () => context.push(AppRoutes.adventure(adventure.id)),
            );
          },
        ),
    ];
  }
}

/// En-tête des maquettes : logo, nom de l'application et accroche.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, const Color(0xFF0A4A3A)],
                  ),
                ),
                child: Icon(Icons.key, color: context.kenzColors.gold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Kenz',
                style: textTheme.headlineSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              tooltip: context.tr('Réglages'),
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            context.tr("Quelle aventure aujourd'hui ?"),
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('Résous les énigmes, trouve le trésor.'),
          style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Barre de recherche et pastilles de filtre (difficulté, ville).
class _Filters extends StatelessWidget {
  const _Filters({
    required this.state,
    required this.controller,
    required this.onClear,
  });

  final AdventuresLoaded state;
  final TextEditingController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdventuresCubit>();
    final filter = state.filter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // TextField (et pas SearchBar) : toute la barre de 56 dp est
        // la zone à toucher, et TalkBack la lit comme un seul champ.
        TextField(
          controller: controller,
          onChanged: cubit.search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: context.tr('Ville, site, aventure…'),
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              FilterChip(
                label: Text(context.tr('Toutes')),
                selected: !filter.isActive,
                onSelected: (_) => onClear(),
              ),
              for (final difficulty in Difficulty.values) ...[
                const SizedBox(width: 8),
                FilterChip(
                  avatar: Icon(difficulty.icon, size: 18),
                  label: Text(context.tr(difficulty.label)),
                  selected: filter.difficulty == difficulty,
                  onSelected: (selected) =>
                      cubit.selectDifficulty(selected ? difficulty : null),
                ),
              ],
              for (final city in state.cities) ...[
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.place, size: 18),
                  label: Text(city),
                  selected: filter.city == city,
                  onSelected: (selected) =>
                      cubit.selectCity(selected ? city : null),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
