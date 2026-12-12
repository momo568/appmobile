import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kenz/app/theme.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/presentation/challenges/photo_challenge_view.dart';
import 'package:kenz/features/memories/domain/memory.dart';
import 'package:kenz/features/memories/presentation/memories_cubit.dart';
import 'package:kenz/features/memories/presentation/photo_picker.dart';

import '../../../helpers/challenge_test_helpers.dart';
import '../../../helpers/in_memory_memory_repository.dart';

void main() {
  const challenge = PhotoChallenge(
    instruction: 'Photographie la grande mosaïque.',
  );
  // Le souvenir que le jeu prépare pour l'étape.
  const stepMemory = MemoryDraft.atStep(
    adventureId: 'sbeitla',
    stepName: 'Le Capitole',
    position: (lat: 35.2403, lon: 9.1197),
  );

  late InMemoryMemoryRepository repository;
  late ChallengeCalls calls;

  setUp(() {
    repository = InMemoryMemoryRepository();
    calls = ChallengeCalls();
  });

  Future<void> pumpPhoto(WidgetTester tester, PickPhoto pickPhoto) {
    return tester.pumpWidget(
      BlocProvider(
        create: (_) => MemoriesCubit(repository),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: PhotoChallengeView(
                challenge: challenge,
                onSolved: () => calls.solved++,
                onFailed: () => calls.failed++,
                memory: stepMemory,
                pickPhoto: pickPhoto,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('affiche la consigne et les deux boutons', (tester) async {
    // Arrange + Act
    await pumpPhoto(tester, (_) async => null);

    // Assert
    expect(find.text('Photographie la grande mosaïque.'), findsOneWidget);
    expect(find.text('Prendre la photo'), findsOneWidget);
    expect(find.text('Choisir dans la galerie'), findsOneWidget);
  });

  testWidgets('photo prise → souvenir de l’étape enregistré, onSolved', (
    tester,
  ) async {
    // Arrange
    ImageSource? usedSource;
    await pumpPhoto(tester, (source) async {
      usedSource = source;
      return 'tmp/capitole.jpg';
    });

    // Act
    await tester.tap(find.text('Prendre la photo'));
    await tester.pumpAndSettle();

    // Assert : le souvenir a la photo, le lieu et la position de l'étape.
    final memories = await repository.getAll();
    expect(usedSource, ImageSource.camera);
    expect(memories, hasLength(1));
    expect(memories.single.photoPath, 'tmp/capitole.jpg');
    expect(memories.single.title, 'Le Capitole');
    expect(memories.single.stepName, 'Le Capitole');
    expect(memories.single.adventureId, 'sbeitla');
    expect(memories.single.position, (lat: 35.2403, lon: 9.1197));
    expect(calls.solved, 1);
    expect(calls.failed, 0);
    expect(find.text('Photo enregistrée dans tes souvenirs !'), findsOneWidget);
  });

  testWidgets('galerie : même résultat (utile en mode démo)', (tester) async {
    // Arrange
    ImageSource? usedSource;
    await pumpPhoto(tester, (source) async {
      usedSource = source;
      return 'tmp/galerie.jpg';
    });

    // Act
    await tester.tap(find.text('Choisir dans la galerie'));
    await tester.pumpAndSettle();

    // Assert
    expect(usedSource, ImageSource.gallery);
    expect(calls.solved, 1);
  });

  testWidgets('photo annulée : rien enregistré, on peut réessayer', (
    tester,
  ) async {
    // Arrange : le joueur ferme l'appareil photo sans prendre de photo.
    await pumpPhoto(tester, (_) async => null);

    // Act
    await tester.tap(find.text('Prendre la photo'));
    await tester.pumpAndSettle();

    // Assert : pas d'erreur, pas d'attente de 30 s.
    expect(await repository.getAll(), isEmpty);
    expect(calls.solved, 0);
    expect(calls.failed, 0);
    expect(find.text('Prendre la photo'), findsOneWidget);
  });

  testWidgets('appareil photo refusé : message clair, pas d’échec', (
    tester,
  ) async {
    // Arrange
    await pumpPhoto(
      tester,
      (_) async => throw PlatformException(code: 'camera_access_denied'),
    );

    // Act
    await tester.tap(find.text('Prendre la photo'));
    await tester.pumpAndSettle();

    // Assert
    expect(
      find.textContaining("L'appareil photo n'a pas pu s'ouvrir"),
      findsOneWidget,
    );
    expect(calls.solved, 0);
    expect(calls.failed, 0);
  });

  testWidgets('double appui rapide : une seule photo', (tester) async {
    // Arrange : l'appareil photo met du temps à répondre.
    final answer = Completer<String?>();
    var opened = 0;
    await pumpPhoto(tester, (_) {
      opened++;
      return answer.future;
    });

    // Act : deux appuis avant la réponse.
    await tester.tap(find.text('Prendre la photo'));
    await tester.tap(find.text('Prendre la photo'), warnIfMissed: false);
    answer.complete('tmp/photo.jpg');
    await tester.pumpAndSettle();

    // Assert
    expect(opened, 1);
    expect(await repository.getAll(), hasLength(1));
    expect(calls.solved, 1);
  });
}
