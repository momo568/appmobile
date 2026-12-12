import 'package:hive/hive.dart';

import '../../../core/error/failures.dart';
import '../domain/memory.dart';
import '../domain/memory_repository.dart';
import 'memory_file_store.dart';
import 'memory_model.dart';

/// Souvenirs stockés dans une boîte Hive (une entrée par souvenir,
/// rangée sous son `id`).
class HiveMemoryRepository implements MemoryRepository {
  HiveMemoryRepository(this._box, this._files, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// Nom de la boîte Hive, ouverte dans `main.dart`.
  static const String boxName = 'memories';

  final Box<dynamic> _box;
  final MemoryFileStore _files;

  /// Horloge injectable : les tests choisissent l'heure.
  final DateTime Function() _now;

  @override
  Future<List<Memory>> getAll() async {
    try {
      // Une entrée abîmée est ignorée : les autres souvenirs s'affichent.
      final memories = _box.values.map(_read).nonNulls.toList();
      // Du plus récent au plus ancien.
      memories.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return memories;
    } on Object {
      throw const CacheFailure('Impossible de lire tes souvenirs.');
    }
  }

  @override
  Future<Memory?> getById(String id) async {
    try {
      return _read(_box.get(id));
    } on Object {
      // Boîte illisible : le souvenir est « introuvable ».
      return null;
    }
  }

  /// Convertit une entrée de la boîte en souvenir.
  /// `null` si elle est absente ou abîmée (champ manquant, mauvais type).
  Memory? _read(Object? entry) {
    if (entry is! Map) return null;
    try {
      return MemoryModel.fromJson(entry);
    } on Object {
      return null;
    }
  }

  @override
  Future<Memory> add(MemoryDraft draft) async {
    // Règle 11, vérifiée aussi ici : jamais de souvenir vide en mémoire.
    if (!draft.isValid) {
      throw const CacheFailure(
        'Ajoute une photo, une note ou un audio à ton souvenir.',
      );
    }
    try {
      final createdAt = _now();
      // Les fichiers temporaires sont copiés dans le dossier de l'appli.
      final photo = draft.photoPath;
      final audio = draft.audioPath;
      final keptPhoto = photo == null ? null : await _files.keep(photo);
      final keptAudio = audio == null ? null : await _files.keep(audio);
      final memory = draft
          .copyWith(photoPath: () => keptPhoto, audioPath: () => keptAudio)
          .toMemory(
            id: createdAt.microsecondsSinceEpoch.toString(),
            createdAt: createdAt,
          );
      await _box.put(memory.id, MemoryModel.toJson(memory));
      return memory;
    } on Failure {
      rethrow;
    } on Object {
      throw const CacheFailure("Impossible d'enregistrer ce souvenir.");
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final memory = await getById(id);
      await _box.delete(id);
      // Les fichiers d'abord effacés de la boîte, puis du téléphone.
      for (final path in [memory?.photoPath, memory?.audioPath]) {
        if (path != null) await _files.remove(path);
      }
    } on Object {
      throw const CacheFailure('Impossible de supprimer ce souvenir.');
    }
  }
}
