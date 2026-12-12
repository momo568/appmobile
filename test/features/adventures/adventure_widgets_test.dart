import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/adventures/presentation/cubit/adventures_cubit.dart';
import 'package:kenz/features/adventures/presentation/screens/adventures_screen.dart';
import 'package:kenz/features/adventures/presentation/widgets/adventure_card.dart';

import '../../helpers/adventure_fixtures.dart';

/// Place un widget dans une application minimale, avec le thème de Kenz.
Widget wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: child),
  );
}

void main() {
  group('AdventureCard', () {
    testWidgets('affiche le titre, le lieu et les pastilles', (tester) async {
      await tester.pumpWidget(
        wrap(
          SingleChildScrollView(
            child: AdventureCard(adventure: buildAdventure(), onTap: () {}),
          ),
        ),
      );

      expect(find.text('Le secret de Sufetula'), findsOneWidget);
      expect(find.text('Sbeitla · Kasserine'), findsOneWidget);
      expect(find.text('Moyen'), findsOneWidget);
      expect(find.text('2 h 30'), findsOneWidget);
      expect(find.text('2 étapes'), findsOneWidget);
      expect(find.text('2 lettres'), findsOneWidget);
    });

    testWidgets('est lue comme un bouton par le lecteur d’écran', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var tapped = false;
      await tester.pumpWidget(
        wrap(
          SingleChildScrollView(
            child: AdventureCard(
              adventure: buildAdventure(),
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(
        find.bySemanticsLabel(RegExp(r'^Le secret de Sufetula\. Sbeitla')),
        findsOneWidget,
      );
      final card = tester.getSemantics(find.byType(AdventureCard));
      expect(card.flagsCollection.isButton, isTrue);

      await tester.tap(find.byType(AdventureCard));
      expect(tapped, isTrue);
      semantics.dispose();
    });
  });

  group('AdventuresScreen', () {
    Future<void> pumpScreen(
      WidgetTester tester,
      FakeAdventureRepository repository,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider(
            create: (_) => AdventuresCubit(repository)..load(),
            child: const AdventuresScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('affiche le bandeau « Données hors connexion »', (
      tester,
    ) async {
      await pumpScreen(tester, FakeAdventureRepository(isOffline: true));

      expect(find.text('Données hors connexion'), findsOneWidget);
      expect(find.text('Le secret de Sufetula'), findsOneWidget);
    });

    testWidgets('la recherche sans résultat propose d’effacer les filtres', (
      tester,
    ) async {
      await pumpScreen(tester, FakeAdventureRepository());

      await tester.enterText(find.byType(TextField), 'carthage');
      await tester.pumpAndSettle();
      expect(find.text('Aucun résultat'), findsOneWidget);
      expect(find.text('Le secret de Sufetula'), findsNothing);

      await tester.ensureVisible(find.text('Effacer les filtres'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Effacer les filtres'));
      await tester.pumpAndSettle();
      expect(find.text('Le secret de Sufetula'), findsOneWidget);
    });

    testWidgets('affiche une erreur avec « Réessayer »', (tester) async {
      final repository = FakeAdventureRepository(
        failure: const CacheFailure('Fichier introuvable.'),
      );
      await pumpScreen(tester, repository);

      expect(find.text('Impossible de charger les aventures'), findsOneWidget);

      repository.failure = null;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.text('Le secret de Sufetula'), findsOneWidget);
    });
  });
}
