import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/features/nearby/domain/nearby_sites_repository.dart';
import 'package:kenz/features/nearby/presentation/nearby_sites_screen.dart';
import 'package:kenz/features/places/domain/place_repository.dart';
import 'package:kenz/features/places/presentation/wikipedia_summary_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_nearby_sites_repository.dart';
import '../../helpers/mocks.dart';

void main() {
  const sbeitla = (lat: 35.2403, lon: 9.1197);

  Future<void> pumpScreen(
    WidgetTester tester,
    FakeNearbySitesRepository repository, {
    LocationAccess access = LocationAccess.granted,
    ThemeData? theme,
  }) async {
    // Le résumé Wikipédia (feuille du bas) n'appelle jamais Internet.
    final places = MockPlaceRepository();
    when(() => places.getPlace(any())).thenThrow(const NetworkFailure());
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<NearbySitesRepository>.value(value: repository),
          RepositoryProvider<PlaceRepository>.value(value: places),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          home: NearbySitesScreen(
            location: FakeLocationService(start: sbeitla, access: access),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('distanceLabel : mètres sous 1 km, sinon km avec une virgule', () {
    expect(distanceLabel(420.4), '420 m');
    expect(distanceLabel(1250), '1,3 km');
    expect(distanceLabel(9800), '9,8 km');
  });

  testWidgets('liste des sites avec leur distance et la source', (
    tester,
  ) async {
    // Arrange + Act
    await pumpScreen(
      tester,
      FakeNearbySitesRepository(sites: [forumSite, museumSite]),
    );

    // Assert
    expect(find.text('2 lieux à moins de 10 km'), findsOneWidget);
    expect(find.text('Forum de Sufetula'), findsOneWidget);
    expect(find.text('à 420 m'), findsOneWidget);
    expect(find.text('à 1,3 km'), findsOneWidget);
    expect(find.text('Source : Wikipédia (CC BY-SA)'), findsOneWidget);
  });

  testWidgets('toucher un site ouvre son résumé Wikipédia', (tester) async {
    // Arrange
    await pumpScreen(tester, FakeNearbySitesRepository(sites: [forumSite]));

    // Act
    await tester.tap(find.text('Forum de Sufetula'));
    await tester.pumpAndSettle();

    // Assert
    final card = tester.widget<WikipediaSummaryCard>(
      find.byType(WikipediaSummaryCard),
    );
    expect(card.wikiTitle, 'Forum de Sufetula');
  });

  testWidgets('position refusée : message et bouton « Réessayer »', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      FakeNearbySitesRepository(sites: [forumSite]),
      access: LocationAccess.denied,
    );

    expect(find.text('Recherche impossible'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('aucun site : message clair', (tester) async {
    await pumpScreen(tester, FakeNearbySitesRepository());

    expect(find.text('Aucun site à moins de 10 km'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('clair', AppTheme.light),
    ('sombre', AppTheme.dark),
  ]) {
    testWidgets('accessibilité de la liste (thème $name)', (tester) async {
      // Arrange
      final handle = tester.ensureSemantics();
      await pumpScreen(
        tester,
        FakeNearbySitesRepository(sites: [forumSite, museumSite]),
        theme: theme,
      );

      // Assert : cibles de 48 dp, libellées, texte lisible.
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
