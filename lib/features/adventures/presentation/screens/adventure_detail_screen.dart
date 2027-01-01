import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/theme/kenz_colors.dart';
import '../../../../core/widgets/card_header.dart';
import '../../../../core/widgets/route_map_preview.dart';
import '../../../places/presentation/wikipedia_summary_card.dart';
import '../../../weather/presentation/weather_advice_card.dart';
import '../../domain/entities/adventure.dart';
import '../cubit/adventure_detail_cubit.dart';
import '../cubit/adventure_detail_state.dart';
import '../step_type_ui.dart';
import '../widgets/adventure_cover.dart';
import '../widgets/adventure_info_chips.dart';
import '../widgets/message_view.dart';

/// Détail d'une aventure (`/adventure/:id`) : image (Hero), description,
/// défis, météo, résumé Wikipédia, carte du parcours et « Commencer ».
class AdventureDetailScreen extends StatelessWidget {
  const AdventureDetailScreen({super.key, required this.adventureId});

  final String adventureId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdventureDetailCubit, AdventureDetailState>(
      // switch exhaustif sur l'état scellé.
      builder: (context, state) => switch (state) {
        AdventureDetailLoading() => _SimplePage(
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: context.tr("Chargement de l'aventure"),
            ),
          ),
        ),
        AdventureDetailNotFound() => _SimplePage(
          child: MessageView(
            icon: Icons.travel_explore,
            title: context.tr('Aventure introuvable'),
            message: context.tr(
              "Cette aventure n'existe pas ou n'est plus disponible.",
            ),
            action: FilledButton(
              onPressed: () => context.go(AppRoutes.adventures),
              child: Text(context.tr('Voir les aventures')),
            ),
          ),
        ),
        AdventureDetailError(:final message) => _SimplePage(
          child: MessageView(
            icon: Icons.cloud_off,
            title: context.tr('Impossible de charger cette aventure'),
            message: context.tr(message),
            action: FilledButton.icon(
              onPressed: () =>
                  context.read<AdventureDetailCubit>().load(adventureId),
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('Réessayer')),
            ),
          ),
        ),
        AdventureDetailLoaded(:final adventure) => _DetailView(
          adventure: adventure,
        ),
      },
    );
  }
}

/// Page simple avec un bouton retour (chargement, erreur, introuvable).
class _SimplePage extends StatelessWidget {
  const _SimplePage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const _BackButton()),
      body: child,
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.adventure});

  final Adventure adventure;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    // Sur tablette, le texte reste centré (720 dp au maximum).
    final side = math.max(20.0, (width - 720) / 2);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: math.min(300, width / 2 + 40),
            leading: const _BackButton(),
            flexibleSpace: FlexibleSpaceBar(
              background: AdventureCover(adventure: adventure),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 20, side, 24),
            sliver: SliverList.list(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    adventure.title,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (adventure.imageCredit case final credit?) ...[
                  const SizedBox(height: 4),
                  // Licence CC BY-SA : on doit citer l'auteur de la photo.
                  Text(
                    context.tr('Photo : {credit} (Wikimedia Commons)', {
                      'credit': credit,
                    }),
                    style: textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                AdventureLocation(adventure: adventure),
                const SizedBox(height: 14),
                AdventureInfoChips(adventure: adventure, showDifficulty: true),
                const SizedBox(height: 16),
                Text(adventure.description, style: textTheme.bodyLarge),
                const SizedBox(height: 20),
                _ChallengesCard(adventure: adventure),
                const SizedBox(height: 12),
                // Cartes autonomes de Mahmoud : météo, Wikipédia, parcours.
                WeatherAdviceCard(location: adventure.location),
                const SizedBox(height: 12),
                WikipediaSummaryCard(wikiTitle: adventure.wikiTitle),
                const SizedBox(height: 12),
                RouteMapPreview(points: adventure.stepLocations),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(side, 8, side, 16),
        child: FilledButton.icon(
          onPressed: () => context.push(AppRoutes.play(adventure.id)),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(context.tr("Commencer l'aventure")),
        ),
      ),
    );
  }
}

/// « Ce qui t'attend » : les types de défis, sans dévoiler les lieux
/// (le nom des étapes est la réponse des énigmes).
class _ChallengesCard extends StatelessWidget {
  const _ChallengesCard({required this.adventure});

  final Adventure adventure;

  @override
  Widget build(BuildContext context) {
    final types = adventure.challengeTypes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardHeader(
              icon: Icons.emoji_events_outlined,
              title: context.tr("Ce qui t'attend"),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('{types} sur {steps}.', {
                'types': context.count(types.length, 'type de défi', 'types de défis'),
                'steps': context.count(adventure.stepCount, 'étape', 'étapes'),
              }),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in types)
                  InfoChip(icon: type.icon, label: context.tr(type.label)),
              ],
            ),
            if (adventure.photoCount > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    color: context.kenzColors.gold,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr(
                        '{photos} de lieux à débloquer : chaque étape réussie '
                        'te révèle le lieu.',
                        {
                          'photos': context.count(adventure.photoCount, 'photo', 'photos'),
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bouton retour rond, lisible sur l'image.
/// Si l'écran a été ouvert par un lien direct, il ramène à la liste.
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: IconButton(
        tooltip: context.tr('Retour'),
        style: IconButton.styleFrom(
          backgroundColor: colors.surface.withValues(alpha: 0.9),
          foregroundColor: colors.onSurface,
        ),
        icon: const Icon(Icons.arrow_back),
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.adventures),
      ),
    );
  }
}
