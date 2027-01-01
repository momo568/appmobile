import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/anagram_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  Future<ChallengeCalls> pumpAnagram(WidgetTester tester) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        AnagramChallengeView(
          challenge: const AnagramChallenge(
            scrambled: 'TALEUSUF',
            answers: ['sufetula'],
          ),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('affiche les lettres mélangées, lues par TalkBack', (
    tester,
  ) async {
    await pumpAnagram(tester);

    expect(find.text('T'), findsOneWidget);
    expect(find.text('U'), findsNWidgets(2));
    expect(find.bySemanticsLabel(RegExp('Lettres mélangées')), findsOneWidget);
  });

  testWidgets('les 8 lettres tiennent sur une ligne à 360 dp', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await pumpAnagram(tester);

    final first = tester.getCenter(find.text('T'));
    final last = tester.getCenter(find.text('F'));
    expect(last.dy, first.dy);
  });

  testWidgets('le mot remis en ordre valide l’étape', (tester) async {
    final calls = await pumpAnagram(tester);

    await tester.enterText(find.byType(TextField), 'Sufétula');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    expect(calls.solved, 1);
  });
}
