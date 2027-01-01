import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/order_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  group('OrderChallengeView', () {
    final scheme = AppTheme.light.colorScheme;
    // Deux éléments : le mélange donne toujours « Byzantins, Romains ».
    const history = OrderChallenge(items: ['Romains', 'Byzantins']);
    late ChallengeCalls calls;

    setUp(() => calls = ChallengeCalls());

    Future<void> pumpOrder(WidgetTester tester) {
      return tester.pumpWidget(
        wrapChallenge(
          OrderChallengeView(
            challenge: history,
            onSolved: () => calls.solved++,
            onFailed: () => calls.failed++,
          ),
        ),
      );
    }

    /// La poignée (≡) de la ligne [label].
    Finder handleOf(String label) =>
        find.byKey(OrderChallengeView.handleKey(label));

    /// Couleur de fond de la ligne [label].
    Color? rowColor(WidgetTester tester, String label) {
      final row = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      return (row.decoration as BoxDecoration?)?.color;
    }

    /// Glisse la ligne [label] vers le haut, au-dessus de la précédente.
    /// [from] : où le doigt se pose, par rapport au centre de la poignée.
    Future<void> dragUp(
      WidgetTester tester,
      String label, {
      Offset from = Offset.zero,
    }) async {
      final gesture = await tester.startGesture(
        tester.getCenter(handleOf(label)) + from,
      );
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, -15));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    testWidgets('la liste commence mélangée', (tester) async {
      await pumpOrder(tester);

      final romains = tester.getCenter(find.text('Romains'));
      final byzantins = tester.getCenter(find.text('Byzantins'));
      expect(byzantins.dy, lessThan(romains.dy));
    });

    testWidgets('vérifier sans changer l’ordre → rouge et onFailed', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpOrder(tester);

      // Act : agir, une seule action
      await tester.tap(find.text('Vérifier l’ordre'));
      await tester.pump();

      // Assert : vérifier
      expect(calls.failed, 1);
      expect(calls.solved, 0);
      expect(rowColor(tester, 'Romains'), scheme.errorContainer);
      expect(find.text('Ce n’est pas le bon ordre…'), findsOneWidget);
    });

    testWidgets('remonter « Romains » puis vérifier → vert et onSolved', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpOrder(tester);
      await dragUp(tester, 'Romains');

      // Act : agir, une seule action
      await tester.tap(find.text('Vérifier l’ordre'));
      await tester.pump();

      // Assert : vérifier
      expect(calls.solved, 1);
      expect(calls.failed, 0);
      expect(rowColor(tester, 'Romains'), scheme.primaryContainer);
      expect(find.text('Bonne réponse !'), findsOneWidget);
    });

    testWidgets('la poignée réagit aussi au bord de ses 48 dp', (tester) async {
      // Arrange : préparer
      await pumpOrder(tester);

      // Act : agir, le doigt se pose à côté du dessin de l'icône
      await dragUp(tester, 'Romains', from: const Offset(18, 18));

      // Assert : vérifier
      final romains = tester.getCenter(find.text('Romains'));
      final byzantins = tester.getCenter(find.text('Byzantins'));
      expect(romains.dy, lessThan(byzantins.dy));
    });

    testWidgets('après la vérification, le bouton est désactivé', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpOrder(tester);

      // Act : agir, une seule action
      await tester.tap(find.text('Vérifier l’ordre'));
      await tester.pump();

      // Assert : vérifier
      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Vérifier l’ordre'),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('chaque poignée a un nom et mesure au moins 48 dp', (
      tester,
    ) async {
      await pumpOrder(tester);

      for (final label in history.items) {
        expect(
          find.bySemanticsLabel(RegExp('Déplacer « $label »')),
          findsOneWidget,
        );
        final size = tester.getSize(handleOf(label));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });
  });
}
