import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/error/failures.dart';
import 'package:kenz/features/places/domain/place.dart';
import 'package:kenz/features/places/domain/place_repository.dart';
import 'package:kenz/features/places/presentation/wikipedia_summary_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockPlaceRepository repository;

  setUp(() => repository = MockPlaceRepository());

  // La carte lit le repository avec context.read : on le fournit au-dessus.
  Widget buildCard() {
    return MaterialApp(
      home: Scaffold(
        body: RepositoryProvider<PlaceRepository>.value(
          value: repository,
          child: const WikipediaSummaryCard(wikiTitle: 'Sbeïtla'),
        ),
      ),
    );
  }

  testWidgets('affiche le résumé et cite Wikipédia', (tester) async {
    when(() => repository.getPlace('Sbeïtla')).thenAnswer(
      (_) async => const Place(
        title: 'Sbeïtla',
        extract: 'Ville du centre-ouest de la Tunisie.',
      ),
    );

    await tester.pumpWidget(buildCard());
    await tester.pump(); // laisse la réponse arriver

    expect(find.text('À PROPOS DE SBEÏTLA'), findsOneWidget);
    expect(find.text('Ville du centre-ouest de la Tunisie.'), findsOneWidget);
    expect(find.text('Source : Wikipédia (CC BY-SA)'), findsOneWidget);
  });

  testWidgets('erreur : message, puis « Réessayer » recharge le lieu', (
    tester,
  ) async {
    when(() => repository.getPlace('Sbeïtla'))
        .thenThrow(const NetworkFailure());

    await tester.pumpWidget(buildCard());
    await tester.pump();
    expect(find.text('Problème de connexion au réseau.'), findsOneWidget);

    // Le réseau revient.
    when(() => repository.getPlace('Sbeïtla')).thenAnswer(
      (_) async => const Place(title: 'Sbeïtla', extract: 'Ville romaine.'),
    );
    await tester.tap(find.text('Réessayer'));
    await tester.pump();

    expect(find.text('Ville romaine.'), findsOneWidget);
  });
}
