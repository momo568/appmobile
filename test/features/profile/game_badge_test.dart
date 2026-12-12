import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/profile/domain/game_badge.dart';

import '../../helpers/profile_fixtures.dart';

void main() {
  test('aucune partie : aucun badge', () {
    for (final badge in GameBadge.values) {
      expect(badge.isEarnedBy(const []), isFalse, reason: badge.label);
    }
  });

  test('Premier trésor : une partie terminée suffit', () {
    // Arrange : il manque des étapes (pas de certificat).
    final incomplete = result(solvedSteps: 2);

    // Act + Assert
    expect(GameBadge.firstTreasure.isEarnedBy([incomplete]), isTrue);
    expect(GameBadge.explorer.isEarnedBy([incomplete]), isFalse);
  });

  test('Explorateur : toutes les étapes réussies (certificat)', () {
    expect(GameBadge.explorer.isEarnedBy([result()]), isTrue);
  });

  test('Sans indice : 0 indice ET toutes les étapes', () {
    expect(GameBadge.noHint.isEarnedBy([result(hintsUsed: 1)]), isFalse);
    expect(GameBadge.noHint.isEarnedBy([result(hintsUsed: 0)]), isTrue);
    expect(
      GameBadge.noHint.isEarnedBy([result(hintsUsed: 0, solvedSteps: 2)]),
      isFalse,
    );
  });

  test('Rapide : moins d’une heure (59 min oui, 1 h non)', () {
    expect(
      GameBadge.fast.isEarnedBy([
        result(duration: const Duration(minutes: 59)),
      ]),
      isTrue,
    );
    expect(
      GameBadge.fast.isEarnedBy([result(duration: const Duration(hours: 1))]),
      isFalse,
    );
  });

  test('Grand voyageur : 3 aventures DIFFÉRENTES', () {
    // Arrange : 3 parties de la même aventure, puis 3 aventures.
    final sameAdventure = [result(), result(), result()];
    final threeAdventures = [
      result(adventureId: 'sbeitla'),
      result(adventureId: 'bardo'),
      result(adventureId: 'carthage'),
    ];

    // Act + Assert
    expect(GameBadge.traveler.isEarnedBy(sameAdventure), isFalse);
    expect(GameBadge.traveler.isEarnedBy(threeAdventures), isTrue);
  });
}
