import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/translations.dart';
import '../../../core/services/location_service.dart';
import '../../adventures/presentation/widgets/message_view.dart';
import '../../memories/domain/memory_locator.dart';
import '../../places/presentation/wikipedia_summary_card.dart';
import '../../settings/presentation/player_location.dart';
import '../domain/nearby_site.dart';
import '../domain/nearby_sites_repository.dart';
import 'nearby_cubit.dart';
import 'nearby_state.dart';

/// Écran « Sites à proximité » (bonus) : les pages Wikipédia
/// géolocalisées à moins de 10 km du joueur.
class NearbySitesScreen extends StatelessWidget {
  const NearbySitesScreen({super.key, this.location});

  /// GPS utilisé (`null` : celui de l'application).
  final LocationService? location;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NearbyCubit(
        context.read<NearbySitesRepository>(),
        // On cherche à 10 km à la ronde : une position à 3 km près suffit.
        // Dans un bâtiment, le GPS est peu précis, et avec la permission
        // « position approximative », Android annonce environ 2 km.
        MemoryLocator(
          location ?? playerLocation(context),
          timeout: const Duration(seconds: 15),
          maxAccuracy: 3000,
          acceptLastKnown: true,
        ),
      )..search(),
      child: const _NearbyView(),
    );
  }
}

class _NearbyView extends StatelessWidget {
  const _NearbyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Sites à proximité'))),
      body: BlocBuilder<NearbyCubit, NearbyState>(
        builder: (context, state) {
          // switch exhaustif sur l'état sealed.
          return switch (state) {
            NearbySearching() => const _Searching(),
            NearbyLoaded(:final sites) => _SitesList(sites: sites),
            NearbyEmpty() => MessageView(
              icon: Icons.travel_explore,
              title: context.tr('Aucun site à moins de 10 km'),
              message: context.tr(
                'Wikipédia ne connaît aucun lieu autour de toi.',
              ),
              action: const _SbeitlaButton(),
            ),
            NearbyError(:final message) => MessageView(
              icon: Icons.location_off,
              title: context.tr('Recherche impossible'),
              message: context.tr(message),
              action: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    onPressed: () => context.read<NearbyCubit>().search(),
                    child: Text(context.tr('Réessayer')),
                  ),
                  const SizedBox(height: 8),
                  const _SbeitlaButton(),
                ],
              ),
            ),
          };
        },
      ),
    );
  }
}

/// Rien autour du joueur, ou pas de position : on lui montre au moins les
/// sites de l'aventure.
class _SbeitlaButton extends StatelessWidget {
  const _SbeitlaButton();

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => context.read<NearbyCubit>().searchAround(demoPosition),
      icon: const Icon(Icons.account_balance),
      label: Text(context.tr('Voir les sites de Sbeitla')),
    );
  }
}

class _Searching extends StatelessWidget {
  const _Searching();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          // liveRegion : TalkBack annonce la recherche.
          Semantics(
            liveRegion: true,
            child: Text(context.tr('Recherche des sites autour de toi…')),
          ),
        ],
      ),
    );
  }
}

class _SitesList extends StatelessWidget {
  const _SitesList({required this.sites});

  final List<NearbySite> sites;

  /// Ouvre le résumé Wikipédia du site (carte de Mahmoud, avec sa source).
  void _open(BuildContext context, NearbySite site) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: WikipediaSummaryCard(wikiTitle: site.wikiTitle),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          sites.length == 1
              ? context.tr('1 lieu à moins de 10 km')
              : context.tr('{n} lieux à moins de 10 km', {'n': sites.length}),
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final site in sites)
          Card(
            // Les cartes du thème n'ont pas de marge : sans cet espace, elles
            // se touchent.
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.account_balance),
              title: Text(site.title),
              subtitle: Text(
                context.tr('à {distance}', {
                  'distance': context.words(distanceLabel(site.distanceMeters)),
                }),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, site),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          context.tr('Source : Wikipédia (CC BY-SA)'),
          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// « 420 m » sous 1 km, sinon « 1,2 km » (virgule française).
String distanceLabel(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  final km = (meters / 1000).toStringAsFixed(1).replaceAll('.', ',');
  return '$km km';
}
