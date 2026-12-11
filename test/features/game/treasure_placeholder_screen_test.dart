import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/game/domain/game_result.dart';
import 'package:kenz/features/game/presentation/screens/treasure_placeholder_screen.dart';

void main() {
  group('TreasurePlaceholderScreen', () {
    testWidgets('affiche le score, le temps et le code reçus', (tester) async {
      // Arrange : préparer
      final result = GameResult(
        adventureId: 'sbeitla',
        adventureTitle: 'Le secret de Sufetula',
        score: 1340,
        duration: const Duration(hours: 1, minutes: 5),
        letters: const ['S', 'U', 'F', 'E', 'T', 'U', 'L', 'A'],
        solvedSteps: 14,
        totalSteps: 14,
        finishedAt: DateTime(2026, 12, 11, 15),
      );

      // Act : agir, une seule action
      await tester.pumpWidget(
        MaterialApp(home: TreasurePlaceholderScreen(result: result)),
      );

      // Assert : vérifier
      expect(find.text('Score : 1340 points'), findsOneWidget);
      expect(find.text('Temps : 1 h 05 min'), findsOneWidget);
      expect(find.text('Code : SUFETULA'), findsOneWidget);
      expect(find.text('Certificat disponible'), findsOneWidget);
    });

    testWidgets('sans résultat : message simple', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TreasurePlaceholderScreen(result: null)),
      );

      expect(find.text('Aucun résultat à afficher.'), findsOneWidget);
      expect(find.text('Certificat disponible'), findsNothing);
    });
  });
}
