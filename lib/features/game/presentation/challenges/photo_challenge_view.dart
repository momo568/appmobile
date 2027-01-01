import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/l10n/translations.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../../memories/domain/memory.dart';
import '../../../memories/presentation/memories_cubit.dart';
import '../../../memories/presentation/photo_picker.dart';
import '../../../memories/presentation/widgets/memory_photo.dart';

/// Défi `photo` : le joueur prend une photo, qui est enregistrée comme
/// souvenir (avec la position de l'étape), puis l'étape est validée.
///
/// Il n'y a pas de « mauvaise réponse » : si le joueur annule, il peut
/// recommencer, et `onFailed` n'est jamais appelé.
class PhotoChallengeView extends StatefulWidget {
  const PhotoChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    this.memory = const MemoryDraft(),
    this.pickPhoto = pickWithImagePicker,
  });

  final PhotoChallenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  /// Le souvenir à créer, déjà rempli par le jeu (titre, aventure,
  /// étape, position). Il ne manque que la photo.
  final MemoryDraft memory;

  /// Appareil photo ou galerie (une fausse version dans les tests).
  final PickPhoto pickPhoto;

  @override
  State<PhotoChallengeView> createState() => _PhotoChallengeViewState();
}

class _PhotoChallengeViewState extends State<PhotoChallengeView> {
  /// Photo enregistrée : le défi est réussi.
  String? _savedPhoto;

  /// Vrai pendant la prise de vue et l'enregistrement : un 2e appui
  /// rapide est ignoré.
  bool _busy = false;

  /// Message d'erreur (appareil photo refusé, stockage plein…).
  String? _error;

  Future<void> _takePhoto(ImageSource source) async {
    if (_busy || _savedPhoto != null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final path = await widget.pickPhoto(source);
      // Le joueur a annulé : il peut réessayer.
      if (path == null || !mounted) return;
      await context.read<MemoriesCubit>().add(
        widget.memory.copyWith(photoPath: () => path),
      );
      if (!mounted) return;
      setState(() => _savedPhoto = path);
      widget.onSolved();
    } on Failure catch (failure) {
      if (mounted) setState(() => _error = context.tr(failure.message));
    } on Exception {
      // Appareil photo refusé ou indisponible (image_picker).
      if (mounted) {
        setState(
          () => _error =
              context.tr(
                "L'appareil photo n'a pas pu s'ouvrir. Autorise-le dans les "
                'réglages du téléphone, ou choisis une photo de la galerie.',
              ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final saved = _savedPhoto;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // La consigne de l'étape (ex. « Photographie la mosaïque »).
        Card(
          child: ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(widget.challenge.instruction),
          ),
        ),
        const SizedBox(height: 16),
        if (saved != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: MemoryPhoto(
                path: saved,
                semanticLabel: context.tr('Ta photo de l’étape'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              context.tr('Photo enregistrée dans tes souvenirs !'),
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ] else ...[
          FilledButton.icon(
            onPressed: _busy ? null : () => _takePhoto(ImageSource.camera),
            icon: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.photo_camera),
            label: Text(context.tr('Prendre la photo')),
          ),
          const SizedBox(height: 8),
          // Utile en mode démo, quand l'émulateur n'a pas d'appareil photo.
          TextButton.icon(
            onPressed: _busy ? null : () => _takePhoto(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(context.tr('Choisir dans la galerie')),
          ),
        ],
        if (_error case final message?) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: colors.error),
            ),
          ),
        ],
      ],
    );
  }
}
