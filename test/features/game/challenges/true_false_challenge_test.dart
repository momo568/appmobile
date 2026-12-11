import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/true_false_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  final scheme = AppTheme.light.colorScheme;
  const statement = TrueFalseChallenge(
    statement: 'Le pont mesure une cinquantaine de mètres.',
    answer: true,
  );

  Future<ChallengeCalls> pumpStatement(WidgetTester tester) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        TrueFalseChallengeView(
          challenge: statement,
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('« Vrai » alors que c’est vrai → vert et onSolved', (
    tester,
  ) async {
    final calls = await pumpStatement(tester);

    await tester.tap(find.text('Vrai'));
    await tester.pumpAndSettle();

    expect(tileColor(tester, 'Vrai'), scheme.primaryContainer);
    expect(calls.solved, 1);
  });

  testWidgets('« Faux » alors que c’est vrai → rouge et onFailed', (
    tester,
  ) async {
    final calls = await pumpStatement(tester);

    await tester.tap(find.text('Faux'));
    await tester.pumpAndSettle();

    expect(tileColor(tester, 'Faux'), scheme.errorContainer);
    expect(calls.failed, 1);
    expect(calls.solved, 0);
  });
}
