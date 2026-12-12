import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/widgets/torch_toggle.dart';

void main() {
  Future<void> pumpToggle(
    WidgetTester tester, {
    required bool isOn,
    VoidCallback? onPressed,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TorchToggle(isOn: isOn, onPressed: onPressed),
          ),
        ),
      ),
    );
  }

  testWidgets('éteinte : icône barrée et « Allumer »', (tester) async {
    // Arrange + Act
    await pumpToggle(tester, isOn: false, onPressed: () {});

    // Assert
    expect(find.byIcon(Icons.flashlight_off_outlined), findsOneWidget);
    expect(find.byTooltip('Allumer la lampe torche'), findsOneWidget);
  });

  testWidgets('allumée : icône pleine et « Éteindre »', (tester) async {
    // Arrange + Act
    await pumpToggle(tester, isOn: true, onPressed: () {});

    // Assert
    expect(find.byIcon(Icons.flashlight_on), findsOneWidget);
    expect(find.byTooltip('Éteindre la lampe torche'), findsOneWidget);
  });

  testWidgets('toucher appelle onPressed, cible de 48 dp', (tester) async {
    // Arrange
    var taps = 0;
    await pumpToggle(tester, isOn: false, onPressed: () => taps++);

    // Act
    await tester.tap(find.byType(TorchToggle));

    // Assert
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(IconButton)),
      const Size.square(kMinInteractiveDimension),
    );
  });
}
