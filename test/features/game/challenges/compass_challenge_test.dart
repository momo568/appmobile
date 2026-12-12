import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/compass_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  group('CompassChallengeView', () {
    const north = CompassChallenge(
      instruction: 'Oriente ton téléphone vers le nord.',
      targetHeading: 0,
      tolerance: 20,
      holdSeconds: 3,
    );
    late FakeCompassService compass;
    late ChallengeCalls calls;
    // Fausse horloge : on avance le temps à la main, sans attendre.
    late DateTime now;

    setUp(() {
      compass = FakeCompassService();
      calls = ChallengeCalls();
      now = DateTime(2027, 1, 5, 10);
    });

    tearDown(() => compass.dispose());

    Future<void> pumpCompass(WidgetTester tester) {
      return tester.pumpWidget(
        wrapChallenge(
          CompassChallengeView(
            challenge: north,
            onSolved: () => calls.solved++,
            onFailed: () => calls.failed++,
            compass: compass,
            clock: () => now,
          ),
        ),
      );
    }

    testWidgets('au départ, il invite à tourner le téléphone', (tester) async {
      await pumpCompass(tester);

      expect(find.text('Oriente ton téléphone vers le nord.'), findsOneWidget);
      expect(find.text('Tourne doucement ton téléphone…'), findsOneWidget);
    });

    testWidgets('un mauvais cap dit vers où se tourner', (tester) async {
      // Arrange : préparer
      await pumpCompass(tester);

      // Act : agir, une seule action
      compass.turnTo(90);
      await tester.pump();

      // Assert : vérifier
      expect(find.text('Tu vises l’est (90°). Vise le nord.'), findsOneWidget);
    });

    testWidgets('le bon cap tenu 3 secondes appelle onSolved', (tester) async {
      // Arrange : préparer
      await pumpCompass(tester);
      compass.turnTo(5);
      await tester.pump();

      // Act : agir, une seule action
      now = now.add(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 100));

      // Assert : vérifier
      expect(calls.solved, 1);
      expect(calls.failed, 0);
      expect(find.text('Bonne réponse !'), findsOneWidget);
    });

    testWidgets('quitter le cap avant 3 secondes ne valide pas le défi', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpCompass(tester);
      compass.turnTo(5);
      await tester.pump();
      now = now.add(const Duration(seconds: 2));

      // Act : agir, une seule action
      compass.turnTo(90);
      await tester.pump();

      // Assert : vérifier
      now = now.add(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.solved, 0);
      expect(calls.failed, 0);
    });

    testWidgets('sans boussole, un cadran manuel apparaît après 3 s', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpCompass(tester);
      expect(find.byType(Slider), findsNothing);

      // Act : agir, une seule action
      await tester.pump(CompassChallengeView.noCompassDelay);

      // Assert : vérifier
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('la boussole a une description pour le lecteur d’écran', (
      tester,
    ) async {
      // Arrange : préparer
      await pumpCompass(tester);

      // Act : agir, une seule action
      compass.turnTo(90);
      await tester.pump();

      // Assert : vérifier
      expect(
        find.bySemanticsLabel(
          'Boussole : tu vises 90 degrés, il faut viser le nord',
        ),
        findsOneWidget,
      );
    });
  });
}
