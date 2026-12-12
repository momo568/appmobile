import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Range les fichiers d'un souvenir (photo, audio) sur le téléphone.
///
/// La photo de l'appareil photo arrive dans un dossier temporaire que
/// le téléphone peut vider : on la copie dans le dossier de l'application.
abstract interface class MemoryFileStore {
  /// Copie [sourcePath] dans le dossier des souvenirs et renvoie le
  /// nouveau chemin.
  Future<String> keep(String sourcePath);

  /// Supprime le fichier (ne fait rien s'il n'existe plus).
  Future<void> remove(String path);
}

/// Fichiers rangés dans `<documents de l'application>/memories/`.
class AppDirectoryFileStore implements MemoryFileStore {
  Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}/memories').create(recursive: true);
  }

  @override
  Future<String> keep(String sourcePath) async {
    final folder = await _folder();
    // Déjà rangé (ex. souvenir ré-enregistré) : rien à copier.
    if (sourcePath.startsWith(folder.path)) return sourcePath;
    final name = sourcePath.split(RegExp(r'[/\\]')).last;
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final copy = await File(sourcePath).copy('${folder.path}/${stamp}_$name');
    return copy.path;
  }

  @override
  Future<void> remove(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
