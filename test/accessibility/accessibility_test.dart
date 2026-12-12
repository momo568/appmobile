import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/challenge_view.dart';
import 'package:kenz/features/game/presentation/screens/treasure_screen.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/build_app.dart';
import '../helpers/game_result_fixtures.dart';
import '../helpers/in_memory_settings_repository.dart';

/// Les 3 règles d'accessibilité de Flutter, vérifiées sur l'écran affiché :
/// - cibles tactiles d'au moins 48 dp (Android) ;
/// - chaque bouton a un nom lu par TalkBack ;
/// - contraste suffisant entre le texte et son fond.
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// Écran de test à la taille d'un téléphone (360 × 800 dp).
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Un défi seul dans une page, avec le thème clair ou sombre.
Widget wrapChallenge(Challenge challenge, ThemeData theme) {
  return MaterialApp(
    theme: theme,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ChallengeView(
          challenge: challenge,
          onSolved: () {},
          onFailed: () {},
        ),
      ),
    ),
  );
}

void main() {
  // `any()` sur un record LatLon : mocktail a besoin d'une valeur d'exemple.
  setUpAll(() => registerFallbackValue((lat: 0.0, lon: 0.0)));

  // Chaque test est lancé deux fois : thème clair, puis thème sombre.
  for (final (name, preference, theme) in [
    ('clair', ThemePreference.light, AppTheme.light),
    ('sombre', ThemePreference.dark, AppTheme.dark),
  ]) {
    group('thème $name', () {
      testWidgets('liste des aventures', (tester) async {
        // Arrange
        usePhoneSize(tester);
        final semantics = tester.ensureSemantics();

        // Act
        await tester.pumpWidget(
          buildApp(InMemorySettingsRepository(preference)),
        );
        await tester.pumpAndSettle();

        // Assert
        await expectAccessible(tester);
        semantics.dispose();
      });

      testWidgets("détail d'une aventure", (tester) async {
        // Arrange
        usePhoneSize(tester);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          buildApp(InMemorySettingsRepository(preference)),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.ensureVisible(find.text('Le secret de Sufetula'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Le secret de Sufetula'));
        await tester.pumpAndSettle();

        // Assert
        await expectAccessible(tester);
        semantics.dispose();
      });

      testWidgets('réglages', (tester) async {
        // Arrange
        usePhoneSize(tester);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          buildApp(InMemorySettingsRepository(preference)),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.byTooltip('Réglages'));
        await tester.pumpAndSettle();

        // Assert
        await expectAccessible(tester);
        semantics.dispose();
      });

      testWidgets('trésor et certificat', (tester) async {
        // Arrange
        usePhoneSize(tester);
        final semantics = tester.ensureSemantics();

        // Act : afficher l'écran, attendre la fin du coffre animé.
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: TreasureScreen(result: sbeitlaResult()),
          ),
        );
        await tester.pumpAndSettle();

        // Assert
        await expectAccessible(tester);
        semantics.dispose();
      });

      // Les défis simples, chacun dans son état de départ.
      for (final (label, challenge) in <(String, Challenge)>[
        ('GPS', const GpsChallenge()),
        ('QR code', const QrChallenge(qrCode: 'KENZ-01')),
        (
          'quiz',
          const QuizChallenge(choices: ['Néron', 'Hadrien'], answerIndex: 1),
        ),
        (
          'vrai / faux',
          const TrueFalseChallenge(
            statement: 'Sbeitla est au bord de la mer.',
            answer: false,
          ),
        ),
        ('texte', const TextChallenge(answers: ['byzantin'])),
        (
          'anagramme',
          const AnagramChallenge(scrambled: 'TPACOLIE', answers: ['capitole']),
        ),
        ('code', const CodeChallenge(answers: ['1234'])),
      ]) {
        testWidgets('défi $label', (tester) async {
          // Arrange
          usePhoneSize(tester);
          final semantics = tester.ensureSemantics();

          // Act
          await tester.pumpWidget(wrapChallenge(challenge, theme));
          await tester.pumpAndSettle();

          // Assert
          await expectAccessible(tester);
          semantics.dispose();
        });
      }

      // Le quiz après une réponse : tuile verte (bonne réponse)
      // ou rouge (mauvaise), avec son message.
      for (final (label, choice) in [
        ('bonne', 'Hadrien'),
        ('mauvaise', 'Néron'),
      ]) {
        testWidgets('quiz après une $label réponse', (tester) async {
          // Arrange
          usePhoneSize(tester);
          final semantics = tester.ensureSemantics();
          const quiz = QuizChallenge(
            choices: ['Néron', 'Hadrien'],
            answerIndex: 1,
          );
          await tester.pumpWidget(wrapChallenge(quiz, theme));

          // Act
          await tester.tap(find.text(choice));
          await tester.pumpAndSettle();

          // Assert : le texte sur le vert ou le rouge reste lisible.
          await expectAccessible(tester);
          semantics.dispose();
        });
      }
    });
  }
}
