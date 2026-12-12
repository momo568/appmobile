import 'package:equatable/equatable.dart';

import '../../../core/utils/geo_utils.dart';

/// Un souvenir : une photo, une note et/ou un audio, liés à un lieu.
///
/// Règle 11 : un souvenir a **au moins** une photo, une note ou un audio.
/// On ne crée donc jamais un [Memory] directement depuis un formulaire :
/// on passe par un [MemoryDraft], qui vérifie la règle.
class Memory extends Equatable {
  const Memory({
    required this.id,
    required this.createdAt,
    this.title = '',
    this.note,
    this.photoPath,
    this.audioPath,
    this.position,
    this.adventureId,
    this.stepName,
  });

  final String id;
  final DateTime createdAt;

  /// Titre court choisi par le joueur (peut être vide).
  final String title;
  final String? note;

  /// Chemins des fichiers rangés dans le dossier de l'application.
  final String? photoPath;
  final String? audioPath;

  /// Où le souvenir a été créé (`null` si la position est inconnue).
  final LatLon? position;

  /// Aventure et étape d'où vient le souvenir (défi photo), si c'est le cas.
  final String? adventureId;
  final String? stepName;

  bool get hasPhoto => photoPath != null;
  bool get hasNote => note?.trim().isNotEmpty ?? false;
  bool get hasAudio => audioPath != null;

  /// Titre à afficher : celui du joueur, sinon le nom de l'étape,
  /// sinon « Souvenir ».
  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    final step = stepName;
    if (step != null && step.isNotEmpty) return step;
    return 'Souvenir';
  }

  @override
  List<Object?> get props => [
    id,
    createdAt,
    title,
    note,
    photoPath,
    audioPath,
    position,
    adventureId,
    stepName,
  ];
}

/// Souvenir en cours de création (le formulaire « Nouveau souvenir »).
class MemoryDraft extends Equatable {
  const MemoryDraft({
    this.title = '',
    this.note = '',
    this.photoPath,
    this.audioPath,
    this.position,
    this.adventureId,
    this.stepName,
  });

  /// Souvenir d'une étape du jeu (défi photo) : titré avec le nom
  /// du lieu, et placé à la position de l'étape sur la carte.
  const MemoryDraft.atStep({
    required String this.adventureId,
    required String this.stepName,
    required LatLon this.position,
  }) : title = stepName,
       note = '',
       photoPath = null,
       audioPath = null;

  final String title;
  final String note;
  final String? photoPath;
  final String? audioPath;
  final LatLon? position;
  final String? adventureId;
  final String? stepName;

  /// Règle 11 : au moins une photo, une note (pas seulement des espaces)
  /// ou un audio.
  bool get isValid =>
      photoPath != null || note.trim().isNotEmpty || audioPath != null;

  /// Transforme le brouillon en vrai souvenir.
  /// Lève une [StateError] si la règle 11 n'est pas respectée.
  Memory toMemory({required String id, required DateTime createdAt}) {
    if (!isValid) {
      throw StateError(
        'Un souvenir doit avoir au moins une photo, une note ou un audio.',
      );
    }
    final trimmedNote = note.trim();
    return Memory(
      id: id,
      createdAt: createdAt,
      title: title.trim(),
      note: trimmedNote.isEmpty ? null : trimmedNote,
      photoPath: photoPath,
      audioPath: audioPath,
      position: position,
      adventureId: adventureId,
      stepName: stepName,
    );
  }

  // `null` est un choix possible (retirer la photo) : pour ces champs,
  // on passe une fonction qui renvoie la nouvelle valeur.
  MemoryDraft copyWith({
    String? title,
    String? note,
    String? Function()? photoPath,
    String? Function()? audioPath,
    LatLon? Function()? position,
  }) {
    return MemoryDraft(
      title: title ?? this.title,
      note: note ?? this.note,
      photoPath: photoPath != null ? photoPath() : this.photoPath,
      audioPath: audioPath != null ? audioPath() : this.audioPath,
      position: position != null ? position() : this.position,
      adventureId: adventureId,
      stepName: stepName,
    );
  }

  @override
  List<Object?> get props => [
    title,
    note,
    photoPath,
    audioPath,
    position,
    adventureId,
    stepName,
  ];
}
