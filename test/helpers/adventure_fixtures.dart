import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/adventures/domain/entities/adventure.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_catalog.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_step.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/adventures/domain/repositories/adventure_repository.dart';

/// Petite aventure de test (2 étapes), sans réseau ni fichier.
Adventure buildAdventure({
  String id = 'sbeitla',
  String title = 'Le secret de Sufetula',
  String city = 'Sbeitla',
  String governorate = 'Kasserine',
  Difficulty difficulty = Difficulty.medium,
  List<AdventureStep>? steps,
}) {
  return Adventure(
    id: id,
    title: title,
    city: city,
    governorate: governorate,
    difficulty: difficulty,
    durationMinutes: 150,
    wikiTitle: 'Sbeïtla',
    location: (lat: 35.2403, lon: 9.1197),
    image: 'images/sbeitla/cover.jpg',
    description: 'Parcours la ville romaine de Sufetula.',
    secretCode: 'SU',
    coordsVerified: false,
    steps:
        steps ??
        const [
          AdventureStep(
            order: 1,
            name: 'Musée',
            location: (lat: 35.2400, lon: 9.1225),
            riddle: 'Passe par la maison des trésors.',
            hints: ['Près de l’entrée.'],
            challenge: QrChallenge(qrCode: 'KENZ-01'),
            letter: 'S',
          ),
          AdventureStep(
            order: 2,
            name: 'Forum',
            location: (lat: 35.2403, lon: 9.1197),
            riddle: 'Le cœur de la ville.',
            hints: [],
            challenge: QuizChallenge(choices: ['A', 'B'], answerIndex: 0),
            letter: 'U',
          ),
        ],
  );
}

/// Faux repository : renvoie le catalogue donné, ou lance [failure].
class FakeAdventureRepository implements AdventureRepository {
  FakeAdventureRepository({
    List<Adventure>? adventures,
    this.isOffline = false,
    this.failure,
  }) : adventures = adventures ?? [buildAdventure()];

  List<Adventure> adventures;
  bool isOffline;
  Failure? failure;

  /// Nombre d'appels, pour vérifier le rafraîchissement.
  int calls = 0;

  @override
  Future<AdventureCatalog> getAdventures({bool forceRefresh = false}) async {
    calls++;
    final error = failure;
    if (error != null) throw error;
    return AdventureCatalog(adventures: adventures, isOffline: isOffline);
  }

  @override
  Future<Adventure?> getAdventureById(String id) async {
    final catalog = await getAdventures();
    for (final adventure in catalog.adventures) {
      if (adventure.id == id) return adventure;
    }
    return null;
  }
}
