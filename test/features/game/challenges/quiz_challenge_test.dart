import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/quiz_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  final scheme = AppTheme.light.colorScheme;
  const quiz = QuizChallenge(
    choices: ['Antonin le Pieux', 'Jules César', 'Néron', 'Constantin'],
    answerIndex: 0,
  );

  Future<ChallengeCalls> pumpQuiz(WidgetTester tester) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        QuizChallengeView(
          challenge: quiz,
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('bonne réponse → vert et onSolved', (tester) async {
    final calls = await pumpQuiz(tester);
    expect(
      tileColor(tester, 'Antonin le Pieux'),
      isNot(scheme.primaryContainer),
    );

    await tester.tap(find.text('Antonin le Pieux'));
    await tester.pumpAndSettle();

    expect(tileColor(tester, 'Antonin le Pieux'), scheme.primaryContainer);
    expect(find.text('Bonne réponse !'), findsOneWidget);
    expect(calls.solved, 1);
    expect(calls.failed, 0);
  });

  testWidgets('mauvaise réponse → rouge et onFailed', (tester) async {
    final calls = await pumpQuiz(tester);

    await tester.tap(find.text('Néron'));
    await tester.pumpAndSettle();

    expect(tileColor(tester, 'Néron'), scheme.errorContainer);
    expect(
      tileColor(tester, 'Antonin le Pieux'),
      isNot(scheme.primaryContainer),
    );
    expect(find.text("Ce n'est pas ça…"), findsOneWidget);
    expect(calls.failed, 1);
    expect(calls.solved, 0);
  });

  testWidgets('après une réponse, les choix sont bloqués', (tester) async {
    final calls = await pumpQuiz(tester);

    await tester.tap(find.text('Néron'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Antonin le Pieux'));
    await tester.pumpAndSettle();

    expect(calls.failed, 1);
    expect(calls.solved, 0);
  });

  testWidgets('chaque choix est un bouton d’au moins 48 dp', (tester) async {
    await pumpQuiz(tester);

    final choice = find.bySemanticsLabel('Jules César');
    expect(choice, findsOneWidget);
    expect(tester.getSize(choice).height, greaterThanOrEqualTo(48));
  });
}
