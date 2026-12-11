import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/anagram_challenge_view.dart';
import 'package:kenz/features/game/presentation/challenges/code_challenge_view.dart';
import 'package:kenz/features/game/presentation/challenges/qr_challenge_view.dart';
import 'package:kenz/features/game/presentation/challenges/quiz_challenge_view.dart';
import 'package:kenz/features/game/presentation/challenges/text_challenge_view.dart';
import 'package:kenz/features/game/presentation/challenges/true_false_challenge_view.dart';

/// Compte les appels de `onSolved` et `onFailed`.
class Calls {
  int solved = 0;
  int failed = 0;
}

Widget wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

/// Couleur de fond de la tuile qui contient [label].
Color? tileColor(WidgetTester tester, String label) {
  final container = tester.widget<AnimatedContainer>(
    find
        .ancestor(
          of: find.text(label),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
  return (container.decoration as BoxDecoration?)?.color;
}

void main() {
  final scheme = AppTheme.light.colorScheme;

  group('Défi quiz', () {
    const quiz = QuizChallenge(
      choices: ['Antonin le Pieux', 'Jules César', 'Néron', 'Constantin'],
      answerIndex: 0,
    );

    Future<Calls> pumpQuiz(WidgetTester tester) async {
      final calls = Calls();
      await tester.pumpWidget(
        wrap(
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

    testWidgets('chaque choix est un bouton pour le lecteur d’écran', (
      tester,
    ) async {
      await pumpQuiz(tester);
      expect(find.bySemanticsLabel('Jules César'), findsOneWidget);
      // Cible tactile d'au moins 48 dp.
      expect(
        tester.getSize(find.bySemanticsLabel('Jules César')).height,
        greaterThanOrEqualTo(48),
      );
    });
  });

  testWidgets('vrai / faux : « Faux » alors que c’est vrai → onFailed', (
    tester,
  ) async {
    final calls = Calls();
    await tester.pumpWidget(
      wrap(
        TrueFalseChallengeView(
          challenge: const TrueFalseChallenge(
            statement: 'Le pont mesure une cinquantaine de mètres.',
            answer: true,
          ),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );

    await tester.tap(find.text('Faux'));
    await tester.pumpAndSettle();

    expect(tileColor(tester, 'Faux'), scheme.errorContainer);
    expect(calls.failed, 1);
  });

  testWidgets('texte : « BYZANTIN » est accepté', (tester) async {
    final calls = Calls();
    await tester.pumpWidget(
      wrap(
        TextChallengeView(
          challenge: const TextChallenge(answers: ['byzantin', 'byzantins']),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );

    // Bouton désactivé tant que le champ est vide.
    final button = find.widgetWithText(FilledButton, 'Valider');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'BYZANTIN');
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(calls.solved, 1);
    expect(find.text('Bonne réponse !'), findsOneWidget);
  });

  testWidgets('anagramme : affiche les lettres mélangées', (tester) async {
    await tester.pumpWidget(
      wrap(
        AnagramChallengeView(
          challenge: const AnagramChallenge(
            scrambled: 'TALEUSUF',
            answers: ['sufetula'],
          ),
          onSolved: () {},
          onFailed: () {},
        ),
      ),
    );

    expect(find.text('T'), findsOneWidget);
    expect(find.text('U'), findsNWidgets(2));
    expect(find.bySemanticsLabel(RegExp('Lettres mélangées')), findsOneWidget);
  });

  testWidgets('code : un mauvais code → onFailed', (tester) async {
    final calls = Calls();
    await tester.pumpWidget(
      wrap(
        CodeChallengeView(
          challenge: const CodeChallenge(answers: ['sufetula']),
          onSolved: () => calls.solved++,
          onFailed: () => calls.failed++,
        ),
      ),
    );

    expect(find.text('Code de 8 lettres'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'CARTHAGE');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(calls.failed, 1);
    expect(calls.solved, 0);
  });

  group('Défi QR', () {
    const qr = QrChallenge(qrCode: 'KENZ-SBEITLA-01');

    Future<Calls> pumpQr(WidgetTester tester, String? scanned) async {
      final calls = Calls();
      await tester.pumpWidget(
        wrap(
          QrChallengeView(
            challenge: qr,
            // Faux scanner : pas de caméra dans les tests.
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

    testWidgets('le code peut être tapé à la main', (tester) async {
      final calls = await pumpQr(tester, null);
      await tester.tap(find.text('Taper le code à la main'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'kenz-sbeitla-01 ');
      await tester.pump();
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();
      // Saisie à la main : majuscules / minuscules ignorées.
      expect(calls.solved, 1);
    });
  });
}
