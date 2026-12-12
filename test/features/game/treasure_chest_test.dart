import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/game/presentation/widgets/treasure_chest.dart';

void main() {
  Widget wrap({bool disableAnimations = false}) => MaterialApp(
    theme: AppTheme.light,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: const Scaffold(body: Center(child: TreasureChest())),
    ),
  );

  /// Le dessin actuel du coffre.
  ChestPainter painterOf(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(TreasureChest),
        matching: find.byType(CustomPaint),
      ),
    );
    return paint.painter as ChestPainter;
  }

  testWidgets('le coffre commence fermé, puis s’ouvre (AnimationController)', (
    tester,
  ) async {
    // Arrange : au départ, le couvercle est fermé.
    await tester.pumpWidget(wrap());
    expect(painterOf(tester).lid, 0);

    // Act : à mi-chemin, le couvercle est en train de s'ouvrir.
    await tester.pump(const Duration(milliseconds: 900));
    expect(painterOf(tester).lid, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();

    // Assert : à la fin, coffre ouvert et lueur allumée.
    expect(painterOf(tester).lid, 1);
    expect(painterOf(tester).glow, 1);
  });

  testWidgets('moins d’animations demandé : coffre ouvert tout de suite', (
    tester,
  ) async {
    // Arrange + Act : réglage d'accessibilité « moins d'animations ».
    await tester.pumpWidget(wrap(disableAnimations: true));

    // Assert : ouvert dès la première image.
    expect(painterOf(tester).lid, 1);
  });

  testWidgets('TalkBack décrit le coffre', (tester) async {
    // Arrange + Act
    await tester.pumpWidget(wrap());

    // Assert
    expect(find.bySemanticsLabel(RegExp('Coffre au trésor')), findsOneWidget);
  });
}
