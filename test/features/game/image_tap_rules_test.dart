import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/domain/image_tap_rules.dart';

void main() {
  // Étape 8 de Sbeitla : le temple de Jupiter, au centre de la photo.
  const jupiter = ImageTapChallenge(
    image: 'images/sbeitla/capitole.jpg',
    targetX: 0.5,
    targetY: 0.45,
    radius: 0.15,
  );

  group('ImageTapChallengeRules', () {
    test('un toucher au centre de la cible est accepté', () {
      expect(jupiter.accepts(0.5, 0.45), isTrue);
    });

    test('un toucher dans le cercle, près du bord, est accepté', () {
      expect(jupiter.accepts(0.6, 0.55), isTrue);
    });

    test('un toucher juste à l’intérieur du bord est accepté', () {
      expect(jupiter.accepts(0.64, 0.45), isTrue);
    });

    test('un toucher sur le temple de gauche est refusé', () {
      expect(jupiter.accepts(0.15, 0.45), isFalse);
    });

    test('un toucher dans le coin du carré autour du cercle est refusé', () {
      // 0,14 en x et 0,14 en y : dans le carré, mais hors du cercle.
      expect(jupiter.accepts(0.64, 0.59), isFalse);
    });
  });
}
