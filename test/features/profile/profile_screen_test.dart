import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/core/utils/french_format.dart';
import 'package:kenz/features/game/domain/game_result.dart';
import 'package:kenz/features/profile/presentation/profile_cubit.dart';
import 'package:kenz/features/profile/presentation/screens/profile_screen.dart';
import 'package:kenz/features/profile/presentation/widgets/record_result.dart';

import '../../helpers/in_memory_result_repository.dart';
import '../../helpers/profile_fixtures.dart';

void main() {
  /// L'écran Profil avec un historique en mémoire.
  Future<void> pumpProfile(
    WidgetTester tester,
    List<GameResult> results, {
    ThemeData? theme,
  }) async {
    // Taille d'un téléphone : 360 × 800 dp.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => ProfileCubit(InMemoryResultRepository(results))..load(),
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('aucune partie : message et bouton vers les aventures', (
    tester,
  ) async {
    // Arrange + Act
    await pumpProfile(tester, const []);

    // Assert
    expect(find.text('Ton profil est encore vide'), findsOneWidget);
    expect(find.text('Voir les aventures'), findsOneWidget);
  });

  testWidgets('résumé, lettres, badges, meilleurs scores et historique', (
    tester,
  ) async {
    // Arrange : une aventure finie sans indice en 50 min.
    final played = result(
      score: 1340,
      hintsUsed: 0,
      duration: const Duration(minutes: 50),
    );
    final semantics = tester.ensureSemantics();

    // Act
    await pumpProfile(tester, [played]);

    // Assert : résumé lu en une phrase par TalkBack.
    expect(
      find.bySemanticsLabel('${FrenchFormat.number(1340)} meilleur score'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('1 aventure'), findsOneWidget);
    // Lettres gagnées.
    expect(
      find.bySemanticsLabel(
        'Le secret de Sufetula : lettres S, U, F, code complet',
      ),
      findsOneWidget,
    );
    // Badges : gagnés et à gagner.
    expect(
      find.bySemanticsLabel(RegExp(r'^Badge Sans indice, gagné')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Badge Grand voyageur, à gagner')),
      findsOneWidget,
    );
    // Meilleurs scores et historique (plus bas dans la liste).
    await tester.scrollUntilVisible(
      find.text('10 déc. 2026 · 50 min · 3/3 étapes'),
      300,
    );
    expect(find.text('${FrenchFormat.number(1340)} pts'), findsWidgets);
    expect(
      find.bySemanticsLabel(RegExp(r'^Certificat obtenu')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  for (final (name, theme) in [
    ('clair', AppTheme.light),
    ('sombre', AppTheme.dark),
  ]) {
    testWidgets('accessibilité en thème $name : 48 dp, libellés, contraste', (
      tester,
    ) async {
      // Arrange
      final semantics = tester.ensureSemantics();

      // Act
      await pumpProfile(tester, [result(hintsUsed: 0)], theme: theme);

      // Assert
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }

  testWidgets('RecordResult : la partie est enregistrée une seule fois', (
    tester,
  ) async {
    // Arrange
    final repository = InMemoryResultRepository();
    final cubit = ProfileCubit(repository);
    addTearDown(cubit.close);
    Widget treasure() => BlocProvider.value(
      value: cubit,
      child: MaterialApp(
        home: RecordResult(result: result(), child: const Text('Trésor')),
      ),
    );

    // Act : l'écran s'ouvre, puis il est reconstruit.
    await tester.pumpWidget(treasure());
    await tester.pumpWidget(treasure());
    await tester.pump();

    // Assert
    expect(find.text('Trésor'), findsOneWidget);
    expect(repository.saved, hasLength(1));
  });

  testWidgets('RecordResult sans partie (lien direct) : rien enregistré', (
    tester,
  ) async {
    // Arrange
    final repository = InMemoryResultRepository();
    final cubit = ProfileCubit(repository);
    addTearDown(cubit.close);

    // Act
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(
          home: RecordResult(result: null, child: Text('Trésor')),
        ),
      ),
    );
    await tester.pump();

    // Assert
    expect(repository.saved, isEmpty);
  });
}
