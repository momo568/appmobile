import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/qr_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

void main() {
  const qr = QrChallenge(qrCode: 'KENZ-SBEITLA-01');

  /// [scanned] : ce que renvoie le faux scanner (pas de caméra en test).
  Future<ChallengeCalls> pumpQr(WidgetTester tester, String? scanned) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        QrChallengeView(
          challenge: qr,
          scan: (_) async => scanned,
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('le bon QR code valide l’étape', (tester) async {
    final calls = await pumpQr(tester, 'KENZ-SBEITLA-01');

    await tester.tap(find.text('Scanner le QR code'));
    await tester.pumpAndSettle();

    expect(calls.solved, 1);
  });

  testWidgets('un autre QR code → onFailed', (tester) async {
    final calls = await pumpQr(tester, 'https://exemple.tn');

    await tester.tap(find.text('Scanner le QR code'));
    await tester.pumpAndSettle();

    expect(calls.failed, 1);
  });

  testWidgets('scan annulé : rien ne se passe', (tester) async {
    final calls = await pumpQr(tester, null);

    await tester.tap(find.text('Scanner le QR code'));
    await tester.pumpAndSettle();

    expect(calls.solved + calls.failed, 0);
  });

  testWidgets('le code peut être tapé à la main, en minuscules', (
    tester,
  ) async {
    final calls = await pumpQr(tester, null);

    await tester.tap(find.text('Taper le code à la main'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kenz-sbeitla-01 ');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    expect(calls.solved, 1);
  });
}
