import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/speech_service.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/voice_challenge_view.dart';

import '../../../helpers/challenge_test_helpers.dart';

/// Fausse reconnaissance dont le micro répond quand le test le décide.
class SlowSpeechService implements SpeechService {
  final ready = Completer<bool>();
  int listenCalls = 0;

  @override
  Future<bool> initialize() => ready.future;

  @override
  Future<void> listen({
    required String locale,
    required void Function(String text, {required bool isFinal}) onResult,
    required void Function() onDone,
  }) async {
    listenCalls++;
    onResult('le forum', isFinal: true);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  const forum = VoiceChallenge(answers: ['forum'], locale: 'fr_FR');

  /// Le défi avec un faux micro qui « entend » [heard].
  Future<ChallengeCalls> pumpVoice(
    WidgetTester tester, {
    String heard = '',
    bool available = true,
  }) async {
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        VoiceChallengeView(
          challenge: forum,
          speech: FakeSpeechService(heard: heard, available: available),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );
    return calls;
  }

  testWidgets('« c’est le forum » dit à voix haute → réussi', (tester) async {
    // Arrange
    final calls = await pumpVoice(tester, heard: 'je crois que c’est le Forum');

    // Act : appui sur le micro.
    await tester.tap(find.bySemanticsLabel('Parler'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('« je crois que c’est le Forum »'), findsOneWidget);
    expect(find.text('Bonne réponse !'), findsOneWidget);
    expect(calls.solved, 1);
  });

  testWidgets('une autre réponse → raté', (tester) async {
    // Arrange
    final calls = await pumpVoice(tester, heard: 'le théâtre');

    // Act
    await tester.tap(find.bySemanticsLabel('Parler'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Ce n'est pas ça…"), findsOneWidget);
    expect(calls.failed, 1);
    expect(calls.solved, 0);
  });

  testWidgets('rien entendu : ni réussi ni raté, on peut réessayer', (
    tester,
  ) async {
    // Arrange : le faux micro n'entend rien.
    final calls = await pumpVoice(tester);

    // Act
    await tester.tap(find.bySemanticsLabel('Parler'));
    await tester.pumpAndSettle();

    // Assert : pas compté comme une erreur (pas d'attente de 30 s).
    expect(calls.solved + calls.failed, 0);
  });

  testWidgets('micro refusé : message et réponse au clavier', (tester) async {
    // Arrange
    final calls = await pumpVoice(tester, available: false);

    // Act : le micro est refusé, puis le joueur tape sa réponse.
    await tester.tap(find.bySemanticsLabel('Parler'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Forum');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Valider'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('Micro indisponible'), findsOneWidget);
    expect(calls.solved, 1);
  });

  testWidgets('le bouton du micro fait au moins 48 dp', (tester) async {
    // Arrange + Act
    await pumpVoice(tester);

    // Assert
    final size = tester.getSize(find.bySemanticsLabel('Parler'));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  testWidgets('double appui rapide : une seule écoute', (tester) async {
    // Arrange : le micro tarde à répondre.
    final speech = SlowSpeechService();
    final calls = ChallengeCalls();
    await tester.pumpWidget(
      wrapChallenge(
        VoiceChallengeView(
          challenge: forum,
          speech: speech,
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );

    // Act : deux appuis, puis le micro est prêt.
    await tester.tap(find.bySemanticsLabel('Parler'));
    await tester.tap(find.bySemanticsLabel('Parler'));
    speech.ready.complete(true);
    await tester.pumpAndSettle();

    // Assert
    expect(speech.listenCalls, 1);
    expect(calls.solved, 1);
  });
}
