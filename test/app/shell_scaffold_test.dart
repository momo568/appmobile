import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kenz/app/shell_scaffold.dart';

/// Les 3 onglets avec des écrans très simples, dans le vrai ShellScaffold.
Widget buildShell() {
  GoRoute tab(String path, String text) => GoRoute(
    path: path,
    builder: (_, _) => Center(child: Text(text)),
  );
  final router = GoRouter(
    initialLocation: '/adventures',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            ShellScaffold(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [tab('/adventures', 'Écran Aventures')]),
          StatefulShellBranch(routes: [tab('/map', 'Écran Carte')]),
          StatefulShellBranch(routes: [tab('/profile', 'Écran Profil')]),
        ],
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

/// Change la taille de l'écran de test (en dp).
void setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('téléphone (360 dp) : NavigationBar en bas', (tester) async {
    // Arrange
    setScreenSize(tester, const Size(360, 800));

    // Act
    await tester.pumpWidget(buildShell());
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('tablette (800 dp) : NavigationRail sur le côté', (tester) async {
    // Arrange
    setScreenSize(tester, const Size(800, 1280));

    // Act
    await tester.pumpWidget(buildShell());
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Profil'), findsOneWidget);
  });

  testWidgets('pile 600 dp : déjà le rail', (tester) async {
    // Arrange
    setScreenSize(tester, const Size(600, 900));

    // Act
    await tester.pumpWidget(buildShell());
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(NavigationRail), findsOneWidget);
  });

  testWidgets('toucher un onglet du rail ouvre son écran', (tester) async {
    // Arrange
    setScreenSize(tester, const Size(800, 1280));
    await tester.pumpWidget(buildShell());
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text('Carte'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Écran Carte'), findsOneWidget);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.selectedIndex, 1);
  });

  testWidgets('tourner le téléphone garde l’onglet ouvert', (tester) async {
    // Arrange : portrait, onglet Profil.
    setScreenSize(tester, const Size(360, 800));
    await tester.pumpWidget(buildShell());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    // Act : paysage (800 × 360).
    setScreenSize(tester, const Size(800, 360));
    await tester.pumpAndSettle();

    // Assert : le rail apparaît, toujours sur Profil.
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Écran Profil'), findsOneWidget);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.selectedIndex, 2);
  });

  testWidgets('accessibilité : onglets de 48 dp au moins, lus par TalkBack', (
    tester,
  ) async {
    // Arrange
    setScreenSize(tester, const Size(800, 1280));
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildShell());
    await tester.pumpAndSettle();

    // Assert : chaque onglet est lu avec son nom, et la cible est assez grande.
    for (final label in ['Aventures', 'Carte', 'Profil']) {
      expect(find.bySemanticsLabel(RegExp(label)), findsWidgets);
    }
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
