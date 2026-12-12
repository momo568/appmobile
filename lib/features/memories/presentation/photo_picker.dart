import 'package:image_picker/image_picker.dart';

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
