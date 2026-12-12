import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/torch_service.dart';
import 'package:kenz/core/widgets/torch_button.dart';

void main() {
  Future<void> pumpButton(WidgetTester tester, TorchService service) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(actions: [TorchButton(service: service)]),
        ),
      ),
    );
  }

  testWidgets('allumer puis éteindre la lampe', (tester) async {
    // Arrange
    final torch = FakeTorchService();
    await pumpButton(tester, torch);

    // Act : allumer.
    await tester.tap(find.byTooltip('Allumer la lampe torche'));
    await tester.pump();

    // Assert
    expect(torch.isOn, isTrue);
    expect(find.byTooltip('Éteindre la lampe torche'), findsOneWidget);

    // Act : éteindre.
    await tester.tap(find.byTooltip('Éteindre la lampe torche'));
    await tester.pump();

    // Assert
    expect(torch.isOn, isFalse);
  });

  testWidgets('pas de lampe sur le téléphone : message clair', (tester) async {
    // Arrange
    final torch = FakeTorchService(result: TorchResult.unavailable);
    await pumpButton(tester, torch);

    // Act
    await tester.tap(find.byTooltip('Allumer la lampe torche'));
    await tester.pump();

    // Assert
    expect(find.text('Pas de lampe torche sur ce téléphone.'), findsOneWidget);
    expect(torch.isOn, isFalse);
  });

  testWidgets('caméra déjà utilisée : message clair', (tester) async {
    // Arrange
    await pumpButton(tester, FakeTorchService(result: TorchResult.busy));

    // Act
    await tester.tap(find.byTooltip('Allumer la lampe torche'));
    await tester.pump();

    // Assert
    expect(
      find.text('Lampe indisponible : la caméra est déjà utilisée.'),
      findsOneWidget,
    );
  });

  testWidgets('quitter l’écran éteint la lampe', (tester) async {
    // Arrange : lampe allumée.
    final torch = FakeTorchService();
    await pumpButton(tester, torch);
    await tester.tap(find.byTooltip('Allumer la lampe torche'));
    await tester.pump();

    // Act : l'écran disparaît.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));

    // Assert
    expect(torch.isOn, isFalse);
  });

  testWidgets('double appui rapide : un seul allumage', (tester) async {
    // Arrange : la lampe met du temps à répondre.
    final torch = SlowTorchService();
    await pumpButton(tester, torch);

    // Act : deux appuis avant la réponse.
    await tester.tap(find.byTooltip('Allumer la lampe torche'));
    await tester.tap(find.byTooltip('Allumer la lampe torche'));
    torch.answer.complete(TorchResult.on);
    await tester.pump();

    // Assert
    expect(torch.turnOnCalls, 1);
  });
}

/// Fausse lampe qui répond quand le test le décide.
class SlowTorchService implements TorchService {
  final answer = Completer<TorchResult>();
  int turnOnCalls = 0;

  @override
  Future<TorchResult> turnOn() {
    turnOnCalls++;
    return answer.future;
  }

  @override
  Future<void> turnOff() async {}
}
