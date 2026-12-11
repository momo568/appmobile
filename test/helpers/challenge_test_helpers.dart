import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/app/theme.dart';

/// Compte les appels de `onSolved` et `onFailed` d'un widget de défi.
class ChallengeCalls {
  int solved = 0;
  int failed = 0;
}

/// Met un widget de défi dans une page, avec le thème de l'application.
Widget wrapChallenge(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

/// Couleur de fond de la tuile de réponse qui contient [label].
Color? tileColor(WidgetTester tester, String label) {
  final container = tester.widget<AnimatedContainer>(
    find
        .ancestor(
          of: find.text(label),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
  return (container.decoration as BoxDecoration?)?.color;
}
