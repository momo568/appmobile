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

  testWidgets('le mot remis en ordre valide l’étape', (tester) async {
    final calls = await pumpAnagram(tester);

    await tester.enterText(find.byType(TextField), 'Sufétula');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    expect(calls.solved, 1);
  });
}
