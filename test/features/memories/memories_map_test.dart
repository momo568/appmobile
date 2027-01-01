import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/utils/geo_utils.dart';
import 'package:kenz/features/memories/domain/memory.dart';
import 'package:kenz/features/memories/domain/solved_step.dart';
import 'package:kenz/features/memories/presentation/widgets/memories_map.dart';

void main() {
  final capitole = Memory(
    id: 'm1',
    createdAt: DateTime(2026, 12, 10),
    title: 'Le Capitole',
    note: 'Trois temples',
    position: (lat: 35.2403, lon: 9.1197),
  );
  final forum = Memory(
    id: 'm2',
    createdAt: DateTime(2026, 12, 10),
    title: 'Le forum',
    note: 'Grande place',
    position: (lat: 35.2410, lon: 9.1205),
  );
  final withoutPosition = Memory(
    id: 'm3',
    createdAt: DateTime(2026, 12, 11),
    title: 'Sans GPS',
    note: 'Pas de position',
  );

  Future<List<Memory>> pumpMap(
    WidgetTester tester,
    List<Memory> memories,
  ) async {
    final tapped = <Memory>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MemoriesMap(memories: memories, onMemoryTap: tapped.add),
        ),
      ),
    );
    // La carte a besoin de quelques images pour connaître sa taille.
    await tester.pump();
    await tester.pump();
    return tapped;
  }

  testWidgets('un repère par souvenir placé, pas pour les autres', (
    tester,
  ) async {
    // Arrange + Act
    await pumpMap(tester, [capitole, forum, withoutPosition]);

    // Assert
    expect(find.bySemanticsLabel('Souvenir : Le Capitole'), findsOneWidget);
    expect(find.bySemanticsLabel('Souvenir : Le forum'), findsOneWidget);
    expect(find.bySemanticsLabel('Souvenir : Sans GPS'), findsNothing);
    expect(find.text('© OpenStreetMap'), findsOneWidget);
  });

  testWidgets('toucher un repère renvoie son souvenir', (tester) async {
    // Arrange
    final tapped = await pumpMap(tester, [capitole]);

    // Act
    await tester.tap(find.bySemanticsLabel('Souvenir : Le Capitole'));

    // Assert
    expect(tapped, [capitole]);
  });

  testWidgets('les repères font 48 dp (cible tactile)', (tester) async {
    // Arrange + Act
    await pumpMap(tester, [capitole]);

    // Assert
    final size = tester.getSize(
      find.bySemanticsLabel('Souvenir : Le Capitole'),
    );
    expect(size, const Size(48, 48));
  });

  testWidgets('TalkBack : le repère est un bouton à part, avec action', (
    tester,
  ) async {
    // Arrange
    final tapped = await pumpMap(tester, [capitole]);

    // Act : l'action « toucher » de l'accessibilité.
    final node = tester.getSemantics(
      find.bySemanticsLabel('Souvenir : Le Capitole'),
    );
    tester.semantics.tap(find.semantics.byLabel('Souvenir : Le Capitole'));

    // Assert : nœud de 48 dp (pas fusionné avec toute la carte).
    expect(node.rect.size, const Size(48, 48));
    expect(tapped, [capitole]);
  });

  testWidgets('changer de ville déplace la carte déjà ouverte', (tester) async {
    // Arrange : la carte est ouverte sur Sfax.
    const sfax = (lat: 34.7347, lon: 10.7622);
    const sbeitla = (lat: 35.2403, lon: 9.1197);
    Future<void> pumpFocus(LatLon city) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MemoriesMap(
              memories: [capitole],
              onMemoryTap: (_) {},
              focus: [city],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    MapCamera camera() => MapCamera.of(tester.element(find.byType(TileLayer)));
    await pumpFocus(sfax);
    expect(camera().center.longitude, closeTo(10.7622, 0.001));

    // Act
    await pumpFocus(sbeitla);

    // Assert
    expect(camera().center.latitude, closeTo(35.2403, 0.001));
    expect(camera().center.longitude, closeTo(9.1197, 0.001));
  });

  group('étapes réussies', () {
    const museum = SolvedStep(
      adventureId: 'sbeitla',
      adventureTitle: 'Le secret de Sufetula',
      order: 1,
      name: 'Musée',
      position: (lat: 35.2400, lon: 9.1225),
    );

    testWidgets('un drapeau par étape, à côté des souvenirs, cliquable', (
      tester,
    ) async {
      // Arrange
      final tapped = <SolvedStep>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MemoriesMap(
              memories: [capitole],
              onMemoryTap: (_) {},
              solvedSteps: const [museum],
              onStepTap: tapped.add,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final marker = find.bySemanticsLabel(
        'Étape réussie : Musée, Le secret de Sufetula',
      );

      // Act
      await tester.tap(marker);

      // Assert : 48 dp, et le souvenir est toujours là.
      expect(tapped, [museum]);
      expect(tester.getSize(marker), const Size(48, 48));
      expect(find.bySemanticsLabel('Souvenir : Le Capitole'), findsOneWidget);
    });
  });
}
