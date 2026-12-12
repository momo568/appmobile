import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/domain/compass_hold.dart';

void main() {
  // Étape 2 de Sbeitla : le nord (0°) à 20° près, pendant 3 secondes.
  const north = CompassChallenge(
    instruction: 'Oriente ton téléphone vers le nord.',
    targetHeading: 0,
    tolerance: 20,
    holdSeconds: 3,
  );

  group('CompassChallengeRules', () {
    test('l’écart passe par le plus court chemin (350° → 10° de 0°)', () {
      expect(north.offsetFrom(350), closeTo(10, 0.001));
    });

    test('un cap à 15° du nord est accepté', () {
      expect(north.isOnTarget(15), isTrue);
    });

    test('un cap à 340° (20° du nord, la limite) est accepté', () {
      expect(north.isOnTarget(340), isTrue);
    });

    test('un cap à 25° du nord est refusé', () {
      expect(north.isOnTarget(25), isFalse);
    });

    test('un cap plein sud (180°) est refusé', () {
      expect(north.isOnTarget(180), isFalse);
    });
  });

  group('CompassHold', () {
    late CompassHold hold;
    final start = DateTime(2027, 1, 5, 10);

    setUp(() => hold = CompassHold(north));

    test('sans mesure, l’avancement est de 0', () {
      expect(hold.progress(start), 0);
      expect(hold.isOnTarget, isFalse);
    });

    test('le bon cap tenu 3 secondes réussit le défi', () {
      // Arrange : préparer
      hold.update(5, start);

      // Act : agir, une seule action
      final complete = hold.isComplete(start.add(const Duration(seconds: 3)));

      // Assert : vérifier
      expect(complete, isTrue);
    });

    test('le bon cap tenu 1,5 seconde donne la moitié', () {
      // Arrange : préparer
      hold.update(5, start);

      // Act : agir, une seule action
      final progress = hold.progress(
        start.add(const Duration(milliseconds: 1500)),
      );

      // Assert : vérifier
      expect(progress, closeTo(0.5, 0.001));
    });

    test(
      'les petites mesures sur le cap ne remettent pas le chrono à zéro',
      () {
        // Arrange : préparer
        hold.update(5, start);
        hold.update(357, start.add(const Duration(seconds: 1)));

        // Act : agir, une seule action
        hold.update(10, start.add(const Duration(seconds: 2)));

        // Assert : vérifier
        expect(hold.isComplete(start.add(const Duration(seconds: 3))), isTrue);
      },
    );

    test('quitter le cap remet le chronomètre à zéro', () {
      // Arrange : préparer
      hold.update(5, start);

      // Act : agir, une seule action
      hold.update(90, start.add(const Duration(seconds: 2)));

      // Assert : vérifier
      expect(hold.isOnTarget, isFalse);
      expect(hold.progress(start.add(const Duration(seconds: 3))), 0);
    });

    test('après un écart, il faut de nouveau 3 secondes complètes', () {
      // Arrange : préparer
      hold.update(5, start);
      hold.update(90, start.add(const Duration(seconds: 2)));
      hold.update(5, start.add(const Duration(seconds: 3)));

      // Act : agir, une seule action
      final complete = hold.isComplete(start.add(const Duration(seconds: 5)));

      // Assert : vérifier
      expect(complete, isFalse);
    });
  });
}
