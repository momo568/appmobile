import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/image_tap_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  group('ImageTapChallengeView', () {
    final scheme = AppTheme.light.colorScheme;
    // Étape 8 de Sbeitla : le temple de Jupiter, au centre de la photo.
    const jupiter = ImageTapChallenge(
      image: 'images/sbeitla/capitole.jpg',
      targetX: 0.5,
      targetY: 0.45,
      radius: 0.15,
    );
    late ChallengeCalls calls;

    setUp(() => calls = ChallengeCalls());

    Future<void> pumpImageTap(WidgetTester tester) {
      return tester.pumpWidget(
        wrapChallenge(
          ImageTapChallengeView(
            challenge: jupiter,
            onSolved: () => calls.solved++,
            onFailed: () => calls.failed++,
          ),
        ),
      );
    }

    /// Touche la photo au point relatif ([x], [y]), de 0 à 1.
    Future<void> tapImageAt(WidgetTester tester, double x, double y) async {
      final zone = tester.getRect(find.byKey(ImageTapChallengeView.imageKey));
      await tester.tapAt(
        zone.topLeft + Offset(zone.width * x, zone.height * y),
      );
      await tester.pump();
    }

    /// Couleur de l'encadré du message sous la photo.
    Color? feedbackColor(WidgetTester tester) {
      final box = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: find.byType(Text).last,
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      return (box.decoration as BoxDecoration?)?.color;
    }

    testWidgets('toucher le temple du centre → vert et onSolved', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpImageTap(tester);

      // Act : agir, une seule action
      await tapImageAt(tester, 0.52, 0.47);

      // Assert : vérifier
      expect(calls.solved, 1);
      expect(calls.failed, 0);
      expect(find.text('Bonne réponse !'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Bonne zone')), findsOneWidget);
      expect(feedbackColor(tester), scheme.primaryContainer);
    });

    testWidgets('toucher le temple de gauche → rouge et onFailed', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpImageTap(tester);

      // Act : agir, une seule action
      await tapImageAt(tester, 0.12, 0.45);

      // Assert : vérifier
      expect(calls.failed, 1);
      expect(calls.solved, 0);
      expect(find.text("Ce n'est pas ça…"), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Mauvaise zone')), findsOneWidget);
      expect(feedbackColor(tester), scheme.errorContainer);
    });

    testWidgets('après un toucher, la photo ne réagit plus', (tester) async {
      // Arrange : préparer
      await pumpImageTap(tester);
      await tapImageAt(tester, 0.12, 0.45);

      // Act : agir, une seule action
      await tapImageAt(tester, 0.5, 0.45);

      // Assert : vérifier
      expect(calls.failed, 1);
      expect(calls.solved, 0);
    });

    testWidgets('la photo a une description et une grande zone à toucher', (
      tester,
    ) async {
      await pumpImageTap(tester);

      expect(find.bySemanticsLabel(RegExp('Photo à toucher')), findsOneWidget);
      final zone = tester.getSize(find.byKey(ImageTapChallengeView.imageKey));
      expect(zone.width, greaterThanOrEqualTo(48));
      expect(zone.height, greaterThanOrEqualTo(48));
    });
  });
}
