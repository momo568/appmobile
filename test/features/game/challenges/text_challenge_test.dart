import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/text_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  Future<ChallengeCalls> pumpText(WidgetTester tester) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        TextChallengeView(
          challenge: const TextChallenge(answers: ['byzantin', 'byzantins']),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('« Valider » est désactivé tant que le champ est vide', (
    tester,
  ) async {
    await pumpText(tester);

    final button = find.widgetWithText(FilledButton, 'Valider');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
  });

  testWidgets('« BYZANTIN » est accepté', (tester) async {
    final calls = await pumpText(tester);

    await tester.enterText(find.byType(TextField), 'BYZANTIN');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    expect(calls.solved, 1);
    expect(find.text('Bonne réponse !'), findsOneWidget);
  });

  testWidgets('une mauvaise réponse → onFailed', (tester) async {
    final calls = await pumpText(tester);

    await tester.enterText(find.byType(TextField), 'romain');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    expect(calls.failed, 1);
    expect(find.text("Ce n'est pas ça…"), findsOneWidget);
  });
}
