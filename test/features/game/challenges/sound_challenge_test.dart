import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/sound_recorder_service.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/sound_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

/// Faux micro dont la permission répond seulement quand le test le décide.
class SlowPermissionRecorder implements SoundRecorderService {
  final permission = Completer<bool>();

  @override
  Future<bool> requestPermission() => permission.future;

  @override
  Stream<double> decibels() =>
      Stream.periodic(const Duration(milliseconds: 100), (_) => 60);
}

/// Faux micro déjà pris par une autre application : le flux plante.
class BusyMicRecorder implements SoundRecorderService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Stream<double> decibels() =>
      Stream.error(Exception('Micro utilisé par une autre application'));
}

void main() {
  const theatre = SoundChallenge(minSeconds: 10, minDecibels: 55);

  /// Le défi avec un faux micro qui mesure toujours [level] dB.
  Future<ChallengeCalls> pumpSound(
    WidgetTester tester, {
    double level = 60,
    bool granted = true,
  }) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        SoundChallengeView(
          challenge: theatre,
          recorder: FakeSoundRecorderService(level: level, granted: granted),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('10 s à 60 dB → réussi tout seul à la fin du temps', (
    tester,
  ) async {
    // Arrange
    final calls = await pumpSound(tester);

    // Act : on enregistre 5 s, puis 5 s de plus.
    await tester.tap(find.text('Commencer l’enregistrement'));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('5 s / 10 s'), findsOneWidget);
    expect(calls.solved, 0);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Bonne réponse !'), findsOneWidget);
    expect(calls.solved, 1);
  });

  testWidgets('arrêté avant 10 s → « Trop court » (règle 6)', (tester) async {
    // Arrange
    final calls = await pumpSound(tester, level: 90);

    // Act
    await tester.tap(find.text('Commencer l’enregistrement'));
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.text('Arrêter'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('Trop court'), findsOneWidget);
    expect(calls.failed, 1);
    expect(calls.solved, 0);
  });

  testWidgets('10 s mais trop faible (40 dB) → « Pas assez fort »', (
    tester,
  ) async {
    // Arrange
    final calls = await pumpSound(tester, level: 40);

    // Act
    await tester.tap(find.text('Commencer l’enregistrement'));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('Pas assez fort'), findsOneWidget);
    expect(calls.failed, 1);
  });

  testWidgets('micro refusé : message clair, pas d’erreur comptée', (
    tester,
  ) async {
    // Arrange
    final calls = await pumpSound(tester, granted: false);

    // Act
    await tester.tap(find.text('Commencer l’enregistrement'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('Micro refusé'), findsOneWidget);
    expect(calls.solved + calls.failed, 0);
  });

  testWidgets('les jauges sont lues par TalkBack', (tester) async {
    // Arrange + Act
    await pumpSound(tester);

    // Assert
    expect(
      find.bySemanticsLabel(RegExp('^Temps : 0 s / 10 s')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('^Volume :')), findsOneWidget);
  });

  testWidgets('double appui rapide : un seul enregistrement', (tester) async {
    // Arrange : la permission tarde à répondre.
    final recorder = SlowPermissionRecorder();
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        SoundChallengeView(
          challenge: theatre,
          recorder: recorder,
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );

    // Act : deux appuis, puis la permission est accordée.
    await tester.tap(find.text('Commencer l’enregistrement'));
    await tester.tap(find.text('Commencer l’enregistrement'));
    recorder.permission.complete(true);
    await tester.pump(const Duration(seconds: 5));

    // Assert : le temps ne compte pas deux fois plus vite…
    expect(find.text('5 s / 10 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // … et le défi n'est validé qu'une fois.
    expect(calls.solved, 1);
  });

  testWidgets('micro pris par une autre appli : message, pas d’erreur', (
    tester,
  ) async {
    // Arrange
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        SoundChallengeView(
          challenge: theatre,
          recorder: BusyMicRecorder(),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );

    // Act
    await tester.tap(find.text('Commencer l’enregistrement'));
    await tester.pump(const Duration(seconds: 1));

    // Assert : enregistrement arrêté, on peut réessayer, rien n'est compté.
    expect(find.textContaining('Micro indisponible'), findsOneWidget);
    expect(find.text('Commencer l’enregistrement'), findsOneWidget);
    expect(find.text('0 s / 10 s'), findsOneWidget);
    expect(calls.solved + calls.failed, 0);
  });
}
