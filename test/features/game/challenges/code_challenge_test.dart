import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/code_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  Future<ChallengeCalls> pumpCode(WidgetTester tester) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        CodeChallengeView(
          challenge: const CodeChallenge(answers: ['sufetula']),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('indique la longueur du code', (tester) async {
    await pumpCode(tester);
    expect(find.text('Code de 8 lettres'), findsOneWidget);
  });

  testWidgets('un mauvais code → onFailed (touche Entrée du clavier)', (
    tester,
  ) async {
    final calls = await pumpCode(tester);

    await tester.enterText(find.byType(TextField), 'CARTHAGE');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(calls.failed, 1);
    expect(calls.solved, 0);
  });

  testWidgets('le bon code → onSolved', (tester) async {
    final calls = await pumpCode(tester);

    await tester.enterText(find.byType(TextField), 'SUFETULA');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(calls.solved, 1);
  });
}
