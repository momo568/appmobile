import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/widgets/route_map_preview.dart';

void main() {
  testWidgets('sans étape : titre et message, pas de carte', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: RouteMapPreview(points: [])),
      ),
    );

    // En français, zéro est au singulier, comme partout dans l'application.
    expect(find.text('PARCOURS · 0 ÉTAPE'), findsOneWidget);
    expect(find.text('Aucune étape à afficher.'), findsOneWidget);
  });
}
