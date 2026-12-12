import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/game_sensors.dart';
import '../../../core/services/location_service.dart';
import '../../adventures/presentation/widgets/message_view.dart';
import '../../memories/domain/memory_locator.dart';
import '../../places/presentation/wikipedia_summary_card.dart';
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
        MemoryLocator(location ?? context.read<GameSensors>().location),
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
      appBar: AppBar(title: const Text('Sites à proximité')),
      body: BlocBuilder<NearbyCubit, NearbyState>(
        builder: (context, state) {
          // switch exhaustif sur l'état sealed.
          return switch (state) {
            NearbySearching() => const _Searching(),
            NearbyLoaded(:final sites) => _SitesList(sites: sites),
            NearbyEmpty() => const MessageView(
              icon: Icons.travel_explore,
              title: 'Aucun site à moins de 10 km',
              message: 'Wikipédia ne connaît aucun lieu autour de toi.',
            ),
            NearbyError(:final message) => MessageView(
              icon: Icons.location_off,
              title: 'Recherche impossible',
              message: message,
              action: FilledButton(
                onPressed: () => context.read<NearbyCubit>().search(),
                child: const Text('Réessayer'),
              ),
            ),
          };
        },
      ),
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
            child: const Text('Recherche des sites autour de toi…'),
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
          child: WikipediaSummaryCard(wikiTitle: site.title),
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
              ? '1 lieu à moins de 10 km'
              : '${sites.length} lieux à moins de 10 km',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final site in sites)
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance),
              title: Text(site.title),
              subtitle: Text('à ${distanceLabel(site.distanceMeters)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, site),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'Source : Wikipédia (CC BY-SA)',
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
