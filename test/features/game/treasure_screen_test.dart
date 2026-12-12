import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kenz/app/router.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/game/domain/certificate.dart';
import 'package:kenz/features/game/domain/game_result.dart';
import 'package:kenz/features/game/presentation/screens/treasure_screen.dart';

import '../../helpers/game_result_fixtures.dart';

/// L'écran du trésor seul, avec un partage remplaçable.
Widget wrap(GameResult? result, {ShareCertificate? share}) => MaterialApp(
  theme: AppTheme.light,
  home: share == null
      ? TreasureScreen(result: result)
      : TreasureScreen(result: result, share: share),
);

void main() {
  group('TreasureScreen', () {
    testWidgets('affiche le code, le score, le temps et les étapes', (
      tester,
    ) async {
      // Arrange + Act : afficher l'écran, attendre la fin du coffre animé.
      await tester.pumpWidget(wrap(sbeitlaResult()));
      await tester.pumpAndSettle();

      // Assert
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
      // Arrange + Act
      await tester.pumpWidget(wrap(sbeitlaResult()));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Certificat d’explorateur'), findsOneWidget);
      expect(find.text('Le secret de Sufetula · 10 déc. 2026'), findsOneWidget);
    });

    testWidgets('une étape manquante : pas de certificat (règle 10)', (
      tester,
    ) async {
      // Arrange + Act
      await tester.pumpWidget(wrap(sbeitlaResult(solvedSteps: 13)));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Aventure terminée'), findsOneWidget);
      expect(find.text('Certificat d’explorateur'), findsNothing);
      expect(find.text('Partager le certificat'), findsNothing);
      expect(
        find.text('Termine toutes les étapes pour obtenir le certificat.'),
        findsOneWidget,
      );
    });

    testWidgets('« Partager le certificat » envoie le certificat', (
      tester,
    ) async {
      // Arrange : un faux partage qui garde ce qu'on lui envoie.
      final shared = <Certificate>[];
      await tester.pumpWidget(
        wrap(
          sbeitlaResult(),
          share: (certificate) async => shared.add(certificate),
        ),
      );
      await tester.pumpAndSettle();

      // Act
      await tester.ensureVisible(find.text('Partager le certificat'));
      await tester.tap(find.text('Partager le certificat'));
      await tester.pump();

      // Assert
      expect(shared, hasLength(1));
      expect(shared.single.code, 'SUFETULA');
    });

    testWidgets('si le partage échoue : message « Partage impossible »', (
      tester,
    ) async {
      // Arrange : un partage qui lève une erreur.
      await tester.pumpWidget(
        wrap(
          sbeitlaResult(),
          share: (_) async => throw Exception('aucune application'),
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
      // Arrange + Act
      await tester.pumpWidget(wrap(null));

      // Assert
      expect(find.text('Aucun résultat à afficher.'), findsOneWidget);
      expect(find.text('Certificat d’explorateur'), findsNothing);
    });

    testWidgets('tient sur un petit téléphone en paysage', (tester) async {
      // Arrange : écran de 640 × 360.
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // Act
      await tester.pumpWidget(wrap(sbeitlaResult()));
      await tester.pumpAndSettle();

      // Assert : aucun débordement.
      expect(tester.takeException(), isNull);
    });
  });
}
