import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kenz/app/router.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/game/domain/certificate.dart';
import 'package:kenz/features/game/domain/game_result.dart';
import 'package:kenz/features/game/presentation/screens/treasure_screen.dart';

GameResult sbeitlaResult({int solvedSteps = 14}) => GameResult(
  adventureId: 'sbeitla',
  adventureTitle: 'Le secret de Sufetula',
  score: 1340,
  duration: const Duration(hours: 2, minutes: 12),
  letters: const ['S', 'U', 'F', 'E', 'T', 'U', 'L', 'A'],
  solvedSteps: solvedSteps,
  totalSteps: 14,
  finishedAt: DateTime(2026, 12, 10, 17, 30),
);

Widget wrap(GameResult? result) => MaterialApp(
  theme: AppTheme.light,
  home: TreasureScreen(result: result),
);

void main() {
  group('TreasureScreen', () {
    testWidgets('affiche le code, le score, le temps et les étapes', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(sbeitlaResult()));
      await tester.pumpAndSettle();

      expect(find.text('Trésor trouvé !'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Code du trésor : SUFETULA'),
        findsOneWidget,
      );
      expect(find.text('1 340'), findsOneWidget);
      expect(find.text('2 h 12'), findsOneWidget);
      expect(find.text('14/14'), findsOneWidget);
    });

    testWidgets('toutes les étapes réussies : certificat d’explorateur', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(sbeitlaResult()));
      await tester.pumpAndSettle();

      expect(find.text('Certificat d’explorateur'), findsOneWidget);
      expect(find.text('Le secret de Sufetula · 10 déc. 2026'), findsOneWidget);
    });

    testWidgets('une étape manquante : pas de certificat (règle 10)', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(sbeitlaResult(solvedSteps: 13)));
      await tester.pumpAndSettle();

      expect(find.text('Aventure terminée'), findsOneWidget);
      expect(find.text('Certificat d’explorateur'), findsNothing);
      expect(
        find.text('Termine toutes les étapes pour obtenir le certificat.'),
        findsOneWidget,
      );
    });

    testWidgets('« Partager le certificat » envoie le certificat', (
      tester,
    ) async {
      final shared = <Certificate>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: TreasureScreen(
            result: sbeitlaResult(),
            share: (certificate) async => shared.add(certificate),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Partager le certificat'));
      await tester.tap(find.text('Partager le certificat'));
      await tester.pump();

      expect(shared, hasLength(1));
      expect(shared.single.code, 'SUFETULA');
    });

    testWidgets('si le partage échoue : message « Partage impossible »', (
      tester,
    ) async {
      // Arrange : un partage qui lève une erreur.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: TreasureScreen(
            result: sbeitlaResult(),
            share: (_) async => throw Exception('aucune application'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Act
      await tester.ensureVisible(find.text('Partager le certificat'));
      await tester.tap(find.text('Partager le certificat'));
      await tester.pump();

      // Assert : pas de plantage, un message clair.
      expect(tester.takeException(), isNull);
      expect(
        find.text('Partage impossible, réessaie plus tard.'),
        findsOneWidget,
      );
    });

    testWidgets('pas de bouton de partage sans certificat', (tester) async {
      await tester.pumpWidget(wrap(sbeitlaResult(solvedSteps: 13)));
      await tester.pumpAndSettle();

      expect(find.text('Partager le certificat'), findsNothing);
    });

    testWidgets('bouton retour d’Android : retour à la liste des aventures', (
      tester,
    ) async {
      // Arrange : le trésor est le seul écran ouvert (rien derrière).
      final router = GoRouter(
        initialLocation: '/treasure',
        routes: [
          GoRoute(
            path: AppRoutes.adventures,
            builder: (context, state) => const Text('Liste des aventures'),
          ),
          GoRoute(
            path: '/treasure',
            builder: (context, state) =>
                TreasureScreen(result: sbeitlaResult()),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      );
      await tester.pumpAndSettle();

      // Act : appui sur le bouton retour du téléphone.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      // Assert : on est revenu à la liste, l'application reste ouverte.
      expect(find.text('Liste des aventures'), findsOneWidget);
      expect(find.byType(TreasureScreen), findsNothing);
    });

    testWidgets('sans résultat : message simple', (tester) async {
      await tester.pumpWidget(wrap(null));

      expect(find.text('Aucun résultat à afficher.'), findsOneWidget);
      expect(find.text('Certificat d’explorateur'), findsNothing);
    });

    testWidgets('tient sur un petit téléphone en paysage', (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(wrap(sbeitlaResult()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
