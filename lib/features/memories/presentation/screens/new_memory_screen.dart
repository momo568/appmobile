import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router.dart';
import '../../../../core/services/audio_note_service.dart';
import '../../../../core/error/failures.dart';
import '../../domain/memory.dart';
import '../memories_cubit.dart';
import '../widgets/audio_note_recorder.dart';
import '../widgets/memory_photo.dart';

/// Fonction qui prend ou choisit une photo et renvoie son chemin
/// (`null` si le joueur annule). Les tests en passent une fausse.
typedef PickPhoto = Future<String?> Function(ImageSource source);

/// Vraie version : appareil photo ou galerie, avec `image_picker`.
Future<String?> pickWithImagePicker(ImageSource source) async {
  final photo = await ImagePicker().pickImage(
    source: source,
    // Photo réduite : assez nette pour l'écran, légère sur le téléphone.
    maxWidth: 1600,
    imageQuality: 85,
  );
  return photo?.path;
}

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
  });

  final MemoryDraft initial;
  final PickPhoto pickPhoto;

  /// Micro et lecteur de la note vocale (`null` : les vrais).
  final AudioNoteService? audio;

  @override
  State<NewMemoryScreen> createState() => _NewMemoryScreenState();
}

class _NewMemoryScreenState extends State<NewMemoryScreen> {
  late MemoryDraft _draft = widget.initial;
  bool _saving = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final path = await widget.pickPhoto(source);
      if (!mounted || path == null) return;
      setState(() => _draft = _draft.copyWith(photoPath: () => path));
    } on PlatformException {
      // Appareil photo refusé ou absent : message clair.
      if (!mounted) return;
      _showMessage(
        "Impossible d'ouvrir l'appareil photo. Autorise-le dans les "
        'réglages du téléphone, ou choisis une photo de la galerie.',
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
      _showMessage('Souvenir enregistré');
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.map);
      }
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(failure.message);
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
      appBar: AppBar(title: const Text('Nouveau souvenir')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (step != null) ...[
            Text('Étape : $step', style: textTheme.titleMedium),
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
                        semanticLabel: 'Pas encore de photo',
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
                label: Text(photo == null ? 'Prendre une photo' : 'Reprendre'),
              ),
              OutlinedButton.icon(
                onPressed: () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galerie'),
              ),
              if (photo != null)
                TextButton.icon(
                  onPressed: () => setState(
                    () => _draft = _draft.copyWith(photoPath: () => null),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Retirer'),
                ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Titre (facultatif)',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.sentences,
            maxLength: 60,
            onChanged: (value) =>
                setState(() => _draft = _draft.copyWith(title: value)),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'Ce que tu as vu, ressenti…',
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
          _PositionLine(draft: _draft),
          const SizedBox(height: 24),
          // Rappel de la règle 11 tant que le souvenir est vide.
          if (!_draft.isValid)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Ajoute au moins une photo, une note ou un audio.',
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
            label: const Text('Enregistrer le souvenir'),
          ),
        ],
      ),
    );
  }
}

/// Où le souvenir sera placé sur la carte.
class _PositionLine extends StatelessWidget {
  const _PositionLine({required this.draft});

  final MemoryDraft draft;

  @override
  Widget build(BuildContext context) {
    final position = draft.position;
    final colors = Theme.of(context).colorScheme;
    final text = position == null
        ? 'Position non disponible : le souvenir ne sera pas sur la carte.'
        : 'Position : ${position.lat.toStringAsFixed(4)}, '
              '${position.lon.toStringAsFixed(4)}';
    return Row(
      children: [
        Icon(
          position == null ? Icons.location_off : Icons.location_on,
          color: colors.primary,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}
