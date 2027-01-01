import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router.dart';
import '../../../../core/services/audio_note_service.dart';
import '../../../../core/services/game_sensors.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/l10n/translations.dart';
import '../../domain/memory.dart';
import '../../domain/memory_locator.dart';
import '../memories_cubit.dart';
import '../photo_picker.dart';
import '../widgets/audio_note_recorder.dart';
import '../widgets/memory_photo.dart';

/// Écran « Nouveau souvenir » : photo, titre, note et note vocale.
///
/// [initial] pré-remplit le souvenir (ex. position et nom de l'étape
/// quand il vient du défi photo).
class NewMemoryScreen extends StatefulWidget {
  const NewMemoryScreen({
    super.key,
    this.initial = const MemoryDraft(),
    this.pickPhoto = pickWithImagePicker,
    this.audio,
    this.location,
  });

  final MemoryDraft initial;
  final PickPhoto pickPhoto;

  /// Micro et lecteur de la note vocale (`null` : les vrais).
  final AudioNoteService? audio;

  /// GPS pour « Ajouter ma position » (`null` : celui de l'application).
  final LocationService? location;

  @override
  State<NewMemoryScreen> createState() => _NewMemoryScreenState();
}

class _NewMemoryScreenState extends State<NewMemoryScreen> {
  late MemoryDraft _draft = widget.initial;
  bool _saving = false;

  /// Vrai pendant la recherche de la position.
  bool _locating = false;

  /// Pourquoi la position n'a pas été trouvée (`null` : pas d'erreur).
  String? _positionError;

  Future<void> _locate() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _positionError = null;
    });
    final location = widget.location ?? context.read<GameSensors>().location;
    final result = await MemoryLocator(location).locate();
    if (!mounted) return;
    setState(() {
      _locating = false;
      switch (result) {
        case PositionFound(:final position):
          _draft = _draft.copyWith(position: () => position);
        case PositionNotFound(:final message):
          _positionError = message;
      }
    });
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final path = await widget.pickPhoto(source);
      if (!mounted || path == null) return;
      setState(() => _draft = _draft.copyWith(photoPath: () => path));
    } on PlatformException {
      // Appareil photo refusé ou absent : message clair.
      if (!mounted) return;
      _showMessage(
        context.tr(
          "Impossible d'ouvrir l'appareil photo. Autorise-le dans les "
          'réglages du téléphone, ou choisis une photo de la galerie.',
        ),
      );
    }
  }

  Future<void> _save() async {
    // Règle 11 : le bouton est désactivé tant que le brouillon est vide.
    if (!_draft.isValid || _saving) return;
    setState(() => _saving = true);
    try {
      await context.read<MemoriesCubit>().add(_draft);
      if (!mounted) return;
      _showMessage(context.tr('Souvenir enregistré'));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.map);
      }
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(context.tr(failure.message));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final photo = _draft.photoPath;
    final step = _draft.stepName;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Nouveau souvenir'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (step != null) ...[
            Text(
              context.tr('Étape : {name}', {'name': step}),
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
          ],
          // Photo choisie, ou zone vide.
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: photo == null
                  ? ColoredBox(
                      color: colors.surfaceContainerHighest,
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        size: 48,
                        color: colors.onSurfaceVariant,
                        semanticLabel: context.tr('Pas encore de photo'),
                      ),
                    )
                  : MemoryPhoto(path: photo),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _pick(ImageSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: Text(
                  photo == null
                      ? context.tr('Prendre une photo')
                      : context.tr('Reprendre'),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: Text(context.tr('Galerie')),
              ),
              if (photo != null)
                TextButton.icon(
                  onPressed: () => setState(
                    () => _draft = _draft.copyWith(photoPath: () => null),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(context.tr('Retirer')),
                ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            decoration: InputDecoration(
              labelText: context.tr('Titre (facultatif)'),
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.sentences,
            maxLength: 60,
            onChanged: (value) =>
                setState(() => _draft = _draft.copyWith(title: value)),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              labelText: context.tr('Note'),
              hintText: context.tr('Ce que tu as vu, ressenti…'),
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            textCapitalization: TextCapitalization.sentences,
            minLines: 3,
            maxLines: 6,
            onChanged: (value) =>
                setState(() => _draft = _draft.copyWith(note: value)),
          ),
          const SizedBox(height: 8),
          AudioNoteRecorder(
            audioPath: _draft.audioPath,
            service: widget.audio,
            onChanged: (path) =>
                setState(() => _draft = _draft.copyWith(audioPath: () => path)),
          ),
          const SizedBox(height: 16),
          _PositionLine(
            position: _draft.position,
            locating: _locating,
            error: _positionError,
            onLocate: _locate,
            onRemove: () =>
                setState(() => _draft = _draft.copyWith(position: () => null)),
          ),
          const SizedBox(height: 24),
          // Rappel de la règle 11 tant que le souvenir est vide.
          if (!_draft.isValid)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                context.tr('Ajoute au moins une photo, une note ou un audio.'),
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          FilledButton.icon(
            onPressed: _draft.isValid && !_saving ? _save : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.check),
            label: Text(context.tr('Enregistrer le souvenir')),
          ),
        ],
      ),
    );
  }
}

/// Où le souvenir sera placé sur la carte, avec le bouton
/// « Ajouter ma position » (ou « Retirer la position »).
class _PositionLine extends StatelessWidget {
  const _PositionLine({
    required this.position,
    required this.locating,
    required this.error,
    required this.onLocate,
    required this.onRemove,
  });

  final LatLon? position;
  final bool locating;
  final String? error;
  final VoidCallback onLocate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final current = position;
    final text = switch ((current, locating)) {
      (_, true) => context.tr('Recherche de ta position…'),
      (null, false) =>
        context.tr('Pas de position : le souvenir ne sera pas sur la carte.'),
      (final LatLon p, false) =>
        context.tr('Position : {lat}, {lon}', {
          'lat': p.lat.toStringAsFixed(4),
          'lon': p.lon.toStringAsFixed(4),
        }),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (locating)
              const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                current == null ? Icons.location_off : Icons.location_on,
                color: colors.primary,
              ),
            const SizedBox(width: 8),
            // liveRegion : TalkBack annonce la position trouvée.
            Expanded(child: Semantics(liveRegion: true, child: Text(text))),
          ],
        ),
        if (error case final message?) ...[
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              context.tr(message),
              style: textTheme.bodyMedium?.copyWith(color: colors.error),
            ),
          ),
        ],
        const SizedBox(height: 4),
        if (current == null)
          TextButton.icon(
            onPressed: locating ? null : onLocate,
            icon: const Icon(Icons.my_location),
            label: Text(context.tr('Ajouter ma position')),
          )
        else
          TextButton.icon(
            onPressed: onRemove,
            icon: const Icon(Icons.location_disabled),
            label: Text(context.tr('Retirer la position')),
          ),
      ],
    );
  }
}
