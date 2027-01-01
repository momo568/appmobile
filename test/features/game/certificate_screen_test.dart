import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/certificate_pdf_service.dart';
import 'package:kenz/features/game/domain/certificate.dart';
import 'package:kenz/features/game/presentation/screens/certificate_screen.dart';
import 'package:kenz/features/settings/presentation/settings_cubit.dart';

import '../../helpers/game_result_fixtures.dart';
import '../../helpers/in_memory_settings_repository.dart';

const _exportButton = 'Enregistrer ou partager le PDF';

void main() {
  final result = sbeitlaResult();
  final certificate = Certificate(
    adventureTitle: result.adventureTitle,
    code: result.code,
    score: result.score,
    duration: result.duration,
    steps: result.totalSteps,
    date: result.finishedAt,
  );

  Widget buildScreen(InMemorySettingsRepository settings, {SharePdf? share}) {
    return BlocProvider(
      create: (_) => SettingsCubit(settings),
      child: MaterialApp(
        home: CertificateScreen(
          certificate: certificate,
          share: share ?? (_, _) async {},
        ),
      ),
    );
  }

  test('buildCertificatePdf crée un vrai fichier PDF', () async {
    // Arrange : une image de 2 × 2 pixels blancs.
    final pixels = Uint8List.fromList(List.filled(2 * 2 * 4, 255));

    // Act
    final pdf = await buildCertificatePdf((
      pixels: pixels,
      width: 2,
      height: 2,
    ));

    // Assert : un PDF commence toujours par « %PDF ».
    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
  });

  testWidgets('le nom tapé s’écrit sur le certificat', (tester) async {
    await tester.pumpWidget(buildScreen(InMemorySettingsRepository()));

    await tester.enterText(find.byType(TextField), 'Amira Ben Salah');
    await tester.pump();

    // Une fois dans le champ, une fois sur le diplôme.
    expect(find.text('Amira Ben Salah'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sans nom : un message, et aucun PDF', (tester) async {
    var shared = 0;
    await tester.pumpWidget(
      buildScreen(
        InMemorySettingsRepository(),
        share: (_, _) async => shared++,
      ),
    );

    await tester.ensureVisible(find.text(_exportButton));
    await tester.tap(find.text(_exportButton));
    await tester.pump();

    expect(find.text('Écris ton nom pour créer le PDF.'), findsOneWidget);
    expect(shared, 0);
  });

  testWidgets('avec un nom : le PDF est créé et partagé', (tester) async {
    final settings = InMemorySettingsRepository()..playerName = 'Amira';
    Uint8List? shared;
    await tester.pumpWidget(
      buildScreen(settings, share: (pdf, _) async => shared = pdf),
    );

    await tester.ensureVisible(find.text(_exportButton));
    await tester.pump();

    // `runAsync` : l'image et le PDF demandent du vrai temps.
    await tester.runAsync(() async {
      await tester.tap(find.text(_exportButton));
      for (var i = 0; i < 200 && shared == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    });
    await tester.pump();

    expect(String.fromCharCodes(shared?.take(4) ?? const []), '%PDF');
  });
}
