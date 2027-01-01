import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/translations.dart';
import '../../../core/widgets/card_header.dart';
import '../domain/place.dart';
import '../domain/place_repository.dart';
import 'place_cubit.dart';
import 'place_state.dart';

/// Carte autonome « À propos de… » : résumé Wikipédia d'un lieu.
///
/// Elle crée son propre [PlaceCubit] : il suffit de l'ajouter à un écran,
/// par exemple `WikipediaSummaryCard(wikiTitle: adventure.wikiTitle)`.
/// Le [PlaceRepository] est fourni par un `RepositoryProvider` (voir app.dart).
class WikipediaSummaryCard extends StatelessWidget {
  const WikipediaSummaryCard({super.key, required this.wikiTitle});

  /// Titre de la page Wikipédia en français, par exemple « Sbeïtla ».
  final String wikiTitle;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PlaceCubit(context.read<PlaceRepository>())..load(wikiTitle),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<PlaceCubit, PlaceState>(
            // switch exhaustif sur l'état scellé : un cas oublié ne compile pas.
            builder: (context, state) => switch (state) {
              PlaceLoading() => const _LoadingView(),
              PlaceLoaded(:final place) => _PlaceView(place: place),
              PlaceError(:final message) => _ErrorView(
                message: context.tr(message),
                onRetry: () => context.read<PlaceCubit>().load(wikiTitle),
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8),
      child: Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.tr('Chargement du résumé Wikipédia'),
        ),
      ),
    );
  }
}

/// StatefulWidget : « Lire la suite » est un état local à ce widget
/// (setState suffit, pas besoin de Cubit).
class _PlaceView extends StatefulWidget {
  const _PlaceView({required this.place});

  final Place place;

  @override
  State<_PlaceView> createState() => _PlaceViewState();
}

class _PlaceViewState extends State<_PlaceView> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final textTheme = Theme.of(context).textTheme;
    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CardHeader(
          icon: Icons.menu_book_outlined,
          title: context.tr('À propos de {title}', {'title': place.title}),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumbnail(url: place.thumbnailUrl, title: place.title),
            const SizedBox(width: 12),
            Expanded(
              // Animation implicite : la hauteur change en douceur.
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: Text(
                  place.extract,
                  style: textTheme.bodyMedium,
                  maxLines: _expanded ? null : 4,
                  overflow: _expanded ? null : TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                context.tr('Source : Wikipédia (CC BY-SA)'),
                style: textTheme.bodySmall?.copyWith(color: mutedColor),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? context.tr('Réduire') : context.tr('Lire la suite'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Photo du lieu (72 × 72), ou une icône si la page n'en a pas.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url, required this.title});

  final String? url;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      color: colorScheme.primaryContainer,
      child: Icon(Icons.account_balance, color: colorScheme.onPrimaryContainer),
    );
    final imageUrl = url;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox.square(
        dimension: 72,
        child: imageUrl == null
            ? placeholder
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                semanticLabel: context.tr('Photo : {name}', {'name': title}),
                // Pas d'image (hors connexion) : l'icône la remplace.
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CardHeader(
          icon: Icons.menu_book_outlined,
          title: context.tr('À propos'),
        ),
        const SizedBox(height: 8),
        Text(message),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(context.tr('Réessayer')),
        ),
      ],
    );
  }
}
