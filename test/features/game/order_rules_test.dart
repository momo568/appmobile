import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/domain/order_rules.dart';

void main() {
  const history = OrderChallenge(
    items: ['Fondation', 'Arc d’Antonin', 'Arc de Dioclétien', 'Églises'],
  );

  group('OrderChallengeRules.accepts', () {
    test('la liste dans le bon ordre est acceptée', () {
      expect(
        history.accepts([
          'Fondation',
          'Arc d’Antonin',
          'Arc de Dioclétien',
          'Églises',
        ]),
        isTrue,
      );
    });

    test('deux éléments inversés sont refusés', () {
      expect(
        history.accepts([
          'Arc d’Antonin',
          'Fondation',
          'Arc de Dioclétien',
          'Églises',
        ]),
        isFalse,
      );
    });

    test('une liste incomplète est refusée', () {
      expect(history.accepts(['Fondation', 'Arc d’Antonin']), isFalse);
    });
  });

  group('OrderChallengeRules.shuffled', () {
    late Random random;

    setUp(() => random = Random(42));

    test('le mélange garde tous les éléments', () {
      // Act : agir, une seule action
      final shuffled = history.shuffled(random);

      // Assert : vérifier
      expect(shuffled, hasLength(4));
      expect(shuffled.toSet(), history.items.toSet());
    });

    test('le mélange n’est jamais déjà dans le bon ordre', () {
      // Avec 2 éléments, un mélange sur deux tombe sur le bon ordre :
      // on vérifie sur 50 mélanges qu'aucun n'est accepté.
      const two = OrderChallenge(items: ['Romains', 'Byzantins']);

      for (var i = 0; i < 50; i++) {
        expect(two.accepts(two.shuffled(random)), isFalse);
      }
    });

    test('une liste d’un seul élément reste telle quelle', () {
      const one = OrderChallenge(items: ['Seul']);

      expect(one.shuffled(random), ['Seul']);
    });
  });
}
