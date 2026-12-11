import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/app.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';

import 'helpers/in_memory_settings_repository.dart';
import 'helpers/mocks.dart';

/// L'application avec de fausses versions de tous les repositories.
KenzApp buildApp([InMemorySettingsRepository? settings]) {
  return KenzApp(
    settingsRepository: settings ?? InMemorySettingsRepository(),
    placeRepository: MockPlaceRepository(),
    weatherRepository: MockWeatherRepository(),
  );
}

void main() {
  testWidgets("démarre sur l'onglet Aventures avec les 3 onglets", (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Aventures'),
      ),
      findsOneWidget,
    );
    expect(find.text('Carte'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('La liste des aventures arrive bientôt.'), findsOneWidget);
  });

  testWidgets("toucher « Carte » ouvre l'onglet Carte", (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Carte'));
    await tester.pumpAndSettle();

    expect(find.text('La carte des souvenirs arrive bientôt.'), findsOneWidget);
  });

  testWidgets('les réglages passent l’application en thème sombre', (
    tester,
  ) async {
    final settings = InMemorySettingsRepository();
    await tester.pumpWidget(buildApp(settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Thème'), findsOneWidget);

    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(settings.saved, ThemePreference.dark);
  });
}
